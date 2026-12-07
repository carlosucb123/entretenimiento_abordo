import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'catalogo_juegos_controller.dart';
import 'catalogo_juegos_styles.dart';

class CatalogoJuegosFormulario extends StatefulWidget {
  final CatalogoJuegosController controller;
  final Map<String, dynamic>? juego;
  final Future<bool> Function(Map<String, dynamic>) onGuardar;

  const CatalogoJuegosFormulario({
    super.key,
    required this.controller,
    this.juego,
    required this.onGuardar,
  });

  @override
  State<CatalogoJuegosFormulario> createState() =>
      _CatalogoJuegosFormularioState();
}

class _CatalogoJuegosFormularioState
    extends State<CatalogoJuegosFormulario> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController tituloController;
  late final TextEditingController categoriaController;
  late final TextEditingController subcategoriaController;
  late final TextEditingController descripcionController;
  late final TextEditingController urlController;

  bool guardando = false;

  @override
  void initState() {
    super.initState();

    final juego = widget.juego;

    tituloController = TextEditingController(
      text: juego?['titulo']?.toString() ?? '',
    );

    categoriaController = TextEditingController(
      text: juego?['categoria_filtro']?.toString() ?? '',
    );

    subcategoriaController = TextEditingController(
      text: juego?['subcategoria']?.toString() ?? '',
    );

    descripcionController = TextEditingController(
      text: juego?['descripcion_corta']?.toString() ?? '',
    );

    urlController = TextEditingController(
      text: juego?['url_juego']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    tituloController.dispose();
    categoriaController.dispose();
    subcategoriaController.dispose();
    descripcionController.dispose();
    urlController.dispose();
    super.dispose();
  }

  Future<void> seleccionarPortada() async {
    await widget.controller.seleccionarImagen();
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => guardando = true);

    final datos = {
      'id_juego': widget.juego?['id_juego'],
      'titulo': tituloController.text.trim(),
      'categoria_filtro': categoriaController.text.trim(),
      'subcategoria': subcategoriaController.text.trim(),
      'descripcion_corta': descripcionController.text.trim(),
      'url_juego': urlController.text.trim(),
    };

    final resultado = await widget.onGuardar(datos);

    if (!mounted) return;

    setState(() => guardando = false);

    if (resultado) {
      Navigator.of(context).pop();
    }
  }

  Widget construirVistaPrevia() {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final archivo = widget.controller.archivoImagen;
        final imagenActual = widget.juego?['imagen']?.toString();

        Widget contenido;

        if (archivo != null) {
          contenido = FutureBuilder<Uint8List>(
            future: archivo.readAsBytes(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Image.memory(
                  snapshot.data!,
                  fit: BoxFit.contain,
                );
              }

              if (snapshot.hasError) {
                return const Icon(
                  Icons.broken_image_outlined,
                  color: CatalogoJuegosStyles.colorTextoSecundario,
                  size: 42,
                );
              }

              return const Center(
                child: CircularProgressIndicator(
                  color: CatalogoJuegosStyles.colorSecundario,
                ),
              );
            },
          );
        } else if (imagenActual != null && imagenActual.isNotEmpty) {
          contenido = Image.network(
            '${CatalogoJuegosController.urlImagenes}$imagenActual',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.broken_image_outlined,
                color: CatalogoJuegosStyles.colorTextoSecundario,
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
                color: CatalogoJuegosStyles.colorTextoSecundario,
                size: 40,
              ),
              SizedBox(height: 8),
              Text(
                'Sin portada seleccionada',
                style: TextStyle(
                  color: CatalogoJuegosStyles.colorTextoSecundario,
                  fontSize: 13,
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Portada del juego',
              style: CatalogoJuegosStyles.etiqueta,
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 165,
              decoration: BoxDecoration(
                color: CatalogoJuegosStyles.colorFilaAlterna,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: CatalogoJuegosStyles.colorBorde,
                  width: 1.2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: contenido,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: guardando ? null : seleccionarPortada,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: CatalogoJuegosStyles.colorSecundario,
                    side: const BorderSide(
                      color: CatalogoJuegosStyles.colorSecundario,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  icon: const Icon(Icons.folder_open_rounded, size: 19),
                  label: const Text('Seleccionar portada'),
                ),
                if (archivo != null)
                  TextButton.icon(
                    onPressed: guardando
                        ? null
                        : widget.controller.limpiarImagenSeleccionada,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: CatalogoJuegosStyles.colorPeligro,
                    ),
                    label: const Text(
                      'Quitar selección',
                      style: TextStyle(
                        color: CatalogoJuegosStyles.colorPeligro,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Formatos permitidos: JPG, PNG y WEBP. La portada es opcional.',
              style: TextStyle(
                color: CatalogoJuegosStyles.colorTextoSecundario,
                fontSize: 12,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.juego != null;

    return Dialog(
      backgroundColor: CatalogoJuegosStyles.colorSuperficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: CatalogoJuegosStyles.colorPrincipal.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 600,
          maxHeight: 770,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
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
                            CatalogoJuegosStyles.colorPrincipal,
                            CatalogoJuegosStyles.colorSecundario,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.videogame_asset_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        esEdicion ? 'Editar juego' : 'Registrar nuevo juego',
                        style: CatalogoJuegosStyles.tituloSeccion,
                      ),
                    ),
                    IconButton(
                      onPressed:
                          guardando ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      color: CatalogoJuegosStyles.colorTextoSecundario,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: tituloController,
                          style: const TextStyle(
                            color: CatalogoJuegosStyles.colorTexto,
                          ),
                          decoration: CatalogoJuegosStyles.decoracionCampo(
                            etiqueta: 'Título del juego',
                            icono: Icons.sports_esports_rounded,
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Escribe el título'
                              : null,
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: categoriaController,
                          style: const TextStyle(
                            color: CatalogoJuegosStyles.colorTexto,
                          ),
                          decoration: CatalogoJuegosStyles.decoracionCampo(
                            etiqueta: 'Categoría',
                            icono: Icons.category_rounded,
                            ayuda: 'Ej. Arcade, Puzzle, Carreras',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Escribe la categoría'
                              : null,
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: subcategoriaController,
                          style: const TextStyle(
                            color: CatalogoJuegosStyles.colorTexto,
                          ),
                          decoration: CatalogoJuegosStyles.decoracionCampo(
                            etiqueta: 'Subcategoría (opcional)',
                            icono: Icons.label_outline_rounded,
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: descripcionController,
                          maxLines: 3,
                          style: const TextStyle(
                            color: CatalogoJuegosStyles.colorTexto,
                          ),
                          decoration: CatalogoJuegosStyles.decoracionCampo(
                            etiqueta: 'Descripción (opcional)',
                            icono: Icons.description_outlined,
                          ),
                        ),
                        const SizedBox(height: 20),

                        construirVistaPrevia(),

                        const SizedBox(height: 20),
                        TextFormField(
                          controller: urlController,
                          style: const TextStyle(
                            color: CatalogoJuegosStyles.colorTexto,
                          ),
                          decoration: CatalogoJuegosStyles.decoracionCampo(
                            etiqueta: 'Dirección del juego (opcional)',
                            icono: Icons.link_rounded,
                            ayuda: 'Déjalo vacío si todavía no tiene enlace',
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Puedes registrar el juego sin enlace y agregar su dirección posteriormente.',
                            style: TextStyle(
                              color: CatalogoJuegosStyles.colorTextoSecundario,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed:
                          guardando ? null : () => Navigator.pop(context),
                      style: CatalogoJuegosStyles.botonSecundario,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: CatalogoJuegosStyles.botonPrincipal,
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
                          : const Icon(Icons.cloud_upload_rounded),
                      label: Text(
                        guardando
                            ? 'Guardando...'
                            : esEdicion
                                ? 'Actualizar juego'
                                : 'Guardar juego',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}