import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'catalogo_peliculas_styles.dart';

class CatalogoPeliculasFormulario extends StatefulWidget {
  final Map<String, dynamic>? pelicula;

  final Future<bool> Function({
    required String titulo,
    required String categoria,
    required String descripcion,
    Uint8List? portadaBytes,
    String? portadaNombre,
    Uint8List? trailerBytes,
    String? trailerNombre,
  }) onGuardar;

  final String? Function() obtenerError;

  const CatalogoPeliculasFormulario({
    super.key,
    this.pelicula,
    required this.onGuardar,
    required this.obtenerError,
  });

  @override
  State<CatalogoPeliculasFormulario> createState() =>
      _CatalogoPeliculasFormularioState();
}

class _CatalogoPeliculasFormularioState
    extends State<CatalogoPeliculasFormulario> {
  final tituloController = TextEditingController();
  final categoriaController = TextEditingController();
  final descripcionController = TextEditingController();

  Uint8List? portadaBytes;
  String? portadaNombre;

  Uint8List? trailerBytes;
  String? trailerNombre;

  bool guardando = false;

  bool get esEdicion => widget.pelicula != null;

  static const String servidorMultimedia = 'http://192.168.184.11:8080';

  String construirUrl(String? ruta) {
    if (ruta == null || ruta.isEmpty) return '';
    if (ruta.startsWith('http')) return ruta;

    return '$servidorMultimedia${ruta.startsWith('/') ? '' : '/'}$ruta';
  }

  @override
  void initState() {
    super.initState();

    final pelicula = widget.pelicula;

    if (pelicula != null) {
      tituloController.text = pelicula['titulo']?.toString() ?? '';
      categoriaController.text = pelicula['categoria']?.toString() ?? '';
      descripcionController.text = pelicula['descripcion']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    tituloController.dispose();
    categoriaController.dispose();
    descripcionController.dispose();
    super.dispose();
  }

  Future<void> seleccionarPortada() async {
    try {
      final archivo = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (archivo == null) return;

      final bytes = await archivo.readAsBytes();

      if (bytes.isEmpty) {
        mostrarMensaje('No se pudo leer la portada.', esError: true);
        return;
      }

      if (bytes.length > 8 * 1024 * 1024) {
        mostrarMensaje('La portada no puede superar 8 MB.', esError: true);
        return;
      }

      if (!mounted) return;

      setState(() {
        portadaBytes = bytes;
        portadaNombre = archivo.name;
      });
    } catch (e) {
      mostrarMensaje('Error al seleccionar la portada: $e', esError: true);
    }
  }

  Future<void> seleccionarTrailer() async {
    try {
      final archivo = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['mp4'],
      );

      if (archivo == null) return;

      final bytes = await archivo.readAsBytes();

      if (bytes.isEmpty) {
        mostrarMensaje('El tráiler seleccionado está vacío.', esError: true);
        return;
      }

      if (bytes.length > 100 * 1024 * 1024) {
        mostrarMensaje('El tráiler no puede superar 100 MB.', esError: true);
        return;
      }

      if (!mounted) return;

      setState(() {
        trailerBytes = bytes;
        trailerNombre = archivo.name;
      });
    } catch (e) {
      mostrarMensaje('Error al seleccionar el tráiler: $e', esError: true);
    }
  }

  void mostrarMensaje(String mensaje, {bool esError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: esError
            ? CatalogoPeliculasStyles.colorPeligro
            : CatalogoPeliculasStyles.colorExito,
        duration: const Duration(seconds: 5),
        content: Row(
          children: [
            Icon(
              esError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mensaje,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> guardar() async {
    final titulo = tituloController.text.trim();
    final categoria = categoriaController.text.trim();
    final descripcion = descripcionController.text.trim();

    if (titulo.isEmpty || categoria.isEmpty) {
      mostrarMensaje('Completa el título y la categoría.', esError: true);
      return;
    }

    if (!esEdicion && (portadaBytes == null || trailerBytes == null)) {
      mostrarMensaje(
        'Selecciona una portada y un tráiler MP4.',
        esError: true,
      );
      return;
    }

    setState(() {
      guardando = true;
    });

    try {
      final correcto = await widget.onGuardar(
        titulo: titulo,
        categoria: categoria,
        descripcion: descripcion,
        portadaBytes: portadaBytes,
        portadaNombre: portadaNombre,
        trailerBytes: trailerBytes,
        trailerNombre: trailerNombre,
      );

      if (!mounted) return;

      if (correcto) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: CatalogoPeliculasStyles.colorExito,
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    esEdicion
                        ? 'Película actualizada correctamente.'
                        : 'Película registrada correctamente.',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        final detalle = widget.obtenerError();

        mostrarMensaje(
          detalle != null && detalle.isNotEmpty
              ? detalle
              : esEdicion
                  ? 'No se pudo actualizar la película.'
                  : 'No se pudo registrar la película.',
          esError: true,
        );
      }
    } catch (e) {
      mostrarMensaje('Error al guardar la película: $e', esError: true);
    } finally {
      if (mounted) {
        setState(() {
          guardando = false;
        });
      }
    }
  }

  Widget _construirVistaPreviaPortada(String portadaActual) {
    Widget contenido;

    if (portadaBytes != null) {
      contenido = Image.memory(
        portadaBytes!,
        fit: BoxFit.contain,
      );
    } else if (esEdicion && portadaActual.isNotEmpty) {
      contenido = Image.network(
        portadaActual,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.broken_image_outlined,
            color: CatalogoPeliculasStyles.colorTextoSecundario,
            size: 42,
          );
        },
      );
    } else {
      contenido = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            color: CatalogoPeliculasStyles.colorTextoSecundario,
            size: 40,
          ),
          SizedBox(height: 8),
          Text(
            'Sin portada seleccionada',
            style: TextStyle(
              color: CatalogoPeliculasStyles.colorTextoSecundario,
              fontSize: 13,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      height: 155,
      decoration: BoxDecoration(
        color: CatalogoPeliculasStyles.colorFilaAlterna,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: CatalogoPeliculasStyles.colorBorde,
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: contenido,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pelicula = widget.pelicula;

    final portadaActual = construirUrl(
      pelicula?['portada']?.toString(),
    );

    final trailerActual = construirUrl(
      pelicula?['url_trailer']?.toString(),
    );

    return Container(
      width: 590,
      constraints: const BoxConstraints(maxHeight: 770),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: CatalogoPeliculasStyles.colorSuperficie,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CatalogoPeliculasStyles.colorPrincipal.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ENCABEZADO DEL MODAL
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      CatalogoPeliculasStyles.colorPrincipal,
                      CatalogoPeliculasStyles.colorSecundario,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.movie_creation_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  esEdicion ? 'Editar película' : 'Registrar nueva película',
                  style: CatalogoPeliculasStyles.tituloSeccion,
                ),
              ),
              IconButton(
                onPressed: guardando ? null : () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
                color: CatalogoPeliculasStyles.colorTextoSecundario,
              ),
            ],
          ),

          const SizedBox(height: 20),

          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: tituloController,
                    style: CatalogoPeliculasStyles.textoCampo,
                    decoration: CatalogoPeliculasStyles.decoracionCampo(
                      label: 'Título de la película',
                      icono: Icons.movie_rounded,
                    ),
                  ),
                  const SizedBox(height: 15),

                  TextField(
                    controller: categoriaController,
                    style: CatalogoPeliculasStyles.textoCampo,
                    decoration: CatalogoPeliculasStyles.decoracionCampo(
                      label: 'Categoría',
                      icono: Icons.category_rounded,
                      ayuda: 'Ej. Acción, Ciencia Ficción, Comedia',
                    ),
                  ),
                  const SizedBox(height: 15),

                  TextField(
                    controller: descripcionController,
                    maxLines: 3,
                    style: CatalogoPeliculasStyles.textoCampo,
                    decoration: CatalogoPeliculasStyles.decoracionCampo(
                      label: 'Descripción',
                      icono: Icons.description_outlined,
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Portada de la película',
                    style: CatalogoPeliculasStyles.etiqueta,
                  ),
                  const SizedBox(height: 10),

                  _construirVistaPreviaPortada(portadaActual),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: guardando ? null : seleccionarPortada,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CatalogoPeliculasStyles.colorSecundario,
                      side: const BorderSide(
                        color: CatalogoPeliculasStyles.colorSecundario,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: const Icon(Icons.image_rounded, size: 19),
                    label: Text(
                      portadaNombre ?? 'Seleccionar portada (JPG, PNG, WEBP)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Tráiler promocional (MP4)',
                    style: CatalogoPeliculasStyles.etiqueta,
                  ),
                  const SizedBox(height: 8),

                  if (esEdicion && trailerActual.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Ya existe un tráiler registrado. Selecciona otro solo si deseas reemplazarlo.',
                        style: TextStyle(
                          color: CatalogoPeliculasStyles.colorTextoSecundario,
                          fontSize: 12,
                        ),
                      ),
                    ),

                  OutlinedButton.icon(
                    onPressed: guardando ? null : seleccionarTrailer,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CatalogoPeliculasStyles.colorSecundario,
                      side: const BorderSide(
                        color: CatalogoPeliculasStyles.colorSecundario,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    icon: const Icon(Icons.video_file_rounded, size: 19),
                    label: Text(
                      trailerNombre ?? 'Seleccionar tráiler MP4',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  if (trailerBytes != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: CatalogoPeliculasStyles.colorExito,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '$trailerNombre '
                            '(${(trailerBytes!.lengthInBytes / (1024 * 1024)).toStringAsFixed(1)} MB)',
                            style: const TextStyle(
                              color: CatalogoPeliculasStyles.colorExito,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: guardando ? null : () => Navigator.pop(context),
                style: CatalogoPeliculasStyles.botonSecundario,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Cancelar'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: CatalogoPeliculasStyles.botonPrincipal,
                onPressed: guardando ? null : guardar,
                icon: guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        esEdicion
                            ? Icons.save_rounded
                            : Icons.cloud_upload_rounded,
                      ),
                label: Text(
                  guardando
                      ? 'Guardando...'
                      : esEdicion
                          ? 'Actualizar película'
                          : 'Guardar película',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}