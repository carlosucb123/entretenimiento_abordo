import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

import 'catalogo_peliculas_controller.dart';
import 'catalogo_peliculas_formulario.dart';
import 'catalogo_peliculas_styles.dart';
import 'catalogo_peliculas_tabla.dart';

class CatalogoPeliculasScreen extends StatefulWidget {
  const CatalogoPeliculasScreen({
    super.key,
  });

  @override
  State<CatalogoPeliculasScreen> createState() =>
      _CatalogoPeliculasScreenState();
}

class _CatalogoPeliculasScreenState extends State<CatalogoPeliculasScreen> {
  late final CatalogoPeliculasController controller;

  bool errorToken = false;

  @override
  void initState() {
    super.initState();

    final token = LoginController.tokenTecnico;

    controller = CatalogoPeliculasController(
      token: token ?? '',
    );

    if (token == null || token.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          errorToken = true;
        });
      });
    } else {
      controller.cargarPeliculas();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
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

  // =========================================================
  // REGISTRAR PELÍCULA
  // =========================================================

  void abrirFormulario() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: CatalogoPeliculasFormulario(
            obtenerError: () => controller.error,
            onGuardar: ({
              required String titulo,
              required String categoria,
              required String descripcion,
              Uint8List? portadaBytes,
              String? portadaNombre,
              Uint8List? trailerBytes,
              String? trailerNombre,
            }) {
              if (portadaBytes == null ||
                  portadaNombre == null ||
                  trailerBytes == null ||
                  trailerNombre == null) {
                return Future.value(false);
              }

              return controller.registrarPelicula(
                titulo: titulo,
                categoria: categoria,
                descripcion: descripcion,
                portadaBytes: portadaBytes,
                portadaNombre: portadaNombre,
                trailerBytes: trailerBytes,
                trailerNombre: trailerNombre,
              );
            },
          ),
        );
      },
    );
  }

  // =========================================================
  // EDITAR PELÍCULA
  // =========================================================

  void abrirEdicion(Map<String, dynamic> pelicula) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: CatalogoPeliculasFormulario(
            pelicula: pelicula,
            obtenerError: () => controller.error,
            onGuardar: ({
              required String titulo,
              required String categoria,
              required String descripcion,
              Uint8List? portadaBytes,
              String? portadaNombre,
              Uint8List? trailerBytes,
              String? trailerNombre,
            }) {
              final idPelicula = int.tryParse(
                pelicula['id_pelicula']?.toString() ?? '',
              );

              if (idPelicula == null) {
                return Future.value(false);
              }

              return controller.actualizarPelicula(
                idPelicula: idPelicula,
                titulo: titulo,
                categoria: categoria,
                descripcion: descripcion,
                portadaBytes: portadaBytes,
                portadaNombre: portadaNombre,
                trailerBytes: trailerBytes,
                trailerNombre: trailerNombre,
              );
            },
          ),
        );
      },
    );
  }

  // =========================================================
  // DESACTIVAR PELÍCULA
  // =========================================================

  Future<void> confirmarEliminar(int idPelicula) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CatalogoPeliculasStyles.colorSuperficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: CatalogoPeliculasStyles.colorPeligro.withValues(alpha: 0.4),
          ),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: CatalogoPeliculasStyles.colorPeligro,
            ),
            SizedBox(width: 10),
            Text(
              'Desactivar película',
              style: TextStyle(
                color: CatalogoPeliculasStyles.colorTexto,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          '¿Deseas desactivar esta película? Dejará de mostrarse en el catálogo sin borrarse físicamente.',
          style: TextStyle(color: CatalogoPeliculasStyles.colorTextoSecundario),
        ),
        actions: [
          OutlinedButton(
            style: CatalogoPeliculasStyles.botonSecundario,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: CatalogoPeliculasStyles.colorPeligro,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            icon: const Icon(Icons.block_rounded, size: 18),
            label: const Text(
              'Desactivar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final resultado = await controller.eliminarPelicula(idPelicula);

    if (!mounted) return;

    mostrarMensaje(
      resultado
          ? 'Película desactivada correctamente.'
          : controller.error ?? 'No se pudo desactivar la película.',
      esError: !resultado,
    );
  }

  // =========================================================
  // INTERFAZ PRINCIPAL
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CatalogoPeliculasStyles.colorFondo,
      padding: const EdgeInsets.all(24),
      child: errorToken
          ? const Center(
              child: Text(
                'Sesión no autorizada. Inicia sesión nuevamente.',
                style: TextStyle(color: CatalogoPeliculasStyles.colorTexto),
              ),
            )
          : AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ETIQUETA DE MÓDULO
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: CatalogoPeliculasStyles.colorSecundario
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: CatalogoPeliculasStyles.colorSecundario
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_movies_rounded,
                            size: 14,
                            color: CatalogoPeliculasStyles.colorSecundario,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'CINE A BORDO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: CatalogoPeliculasStyles.colorSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ENCABEZADO
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Catálogo de películas',
                                style: CatalogoPeliculasStyles.titulo,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Administración de largometrajes, portadas y tráileres MP4',
                                style: CatalogoPeliculasStyles.subtitulo,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Actualizar catálogo',
                          onPressed: controller.cargando
                              ? null
                              : controller.cargarPeliculas,
                          icon: const Icon(
                            Icons.refresh_rounded,
                            color: CatalogoPeliculasStyles.colorSecundario,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          style: CatalogoPeliculasStyles.botonPrincipal,
                          onPressed: abrirFormulario,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text(
                            'Agregar película',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (controller.cargando)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          color: CatalogoPeliculasStyles.colorSecundario,
                          backgroundColor: CatalogoPeliculasStyles.colorBorde,
                        ),
                      ),

                    if (controller.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          controller.error!,
                          style: const TextStyle(
                            color: CatalogoPeliculasStyles.colorPeligro,
                          ),
                        ),
                      ),

                    const SizedBox(height: 14),

                    // TABLA DE PELÍCULAS
                    Expanded(
                      child: CatalogoPeliculasTabla(
                        controller: controller,
                        onEditar: abrirEdicion,
                        onEliminar: confirmarEliminar,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Total de películas: ${controller.peliculas.length}',
                      style: CatalogoPeliculasStyles.subtitulo,
                    ),
                  ],
                );
              },
            ),
    );
  }
}