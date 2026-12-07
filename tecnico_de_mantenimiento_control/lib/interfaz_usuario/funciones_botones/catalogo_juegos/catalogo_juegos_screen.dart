
import 'package:flutter/material.dart';
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

import 'catalogo_juegos_controller.dart';
import 'catalogo_juegos_formulario.dart';
import 'catalogo_juegos_styles.dart';
import 'catalogo_juegos_tabla.dart';

class CatalogoJuegosScreen extends StatefulWidget {
  const CatalogoJuegosScreen({super.key});

  @override
  State<CatalogoJuegosScreen> createState() =>
      _CatalogoJuegosScreenState();
}

class _CatalogoJuegosScreenState extends State<CatalogoJuegosScreen> {
  late final CatalogoJuegosController controller;

  @override
  void initState() {
    super.initState();

    controller = CatalogoJuegosController(
      token: LoginController.tokenTecnico ?? '',
    );

    controller.cargarJuegos();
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
            ? CatalogoJuegosStyles.colorPeligro
            : CatalogoJuegosStyles.colorExito,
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

  Future<bool> guardarJuego(Map<String, dynamic> datos) async {
    final id = datos['id_juego'];

    final resultado = await controller.guardarJuego(
      idJuego: id is int
          ? id
          : int.tryParse(id?.toString() ?? ''),
      titulo: datos['titulo'] ?? '',
      categoria: datos['categoria_filtro'] ?? '',
      subcategoria: datos['subcategoria'],
      descripcion: datos['descripcion_corta'],
      urlJuego: datos['url_juego'],
    );

    if (!mounted) return resultado;

    mostrarMensaje(
      resultado
          ? 'Juego guardado correctamente.'
          : controller.error ?? 'No se pudo guardar el juego.',
      esError: !resultado,
    );

    return resultado;
  }

  Future<void> abrirFormulario({
    Map<String, dynamic>? juego,
  }) async {
    controller.limpiarImagenSeleccionada();

    await showDialog(
      context: context,
      builder: (context) => CatalogoJuegosFormulario(
        controller: controller,
        juego: juego,
        onGuardar: guardarJuego,
      ),
    );

    controller.limpiarImagenSeleccionada();
  }

  Future<void> confirmarEliminar(int idJuego) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CatalogoJuegosStyles.colorSuperficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: CatalogoJuegosStyles.colorPeligro
                .withValues(alpha: 0.4),
          ),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: CatalogoJuegosStyles.colorPeligro,
            ),
            SizedBox(width: 10),
            Text(
              'Desactivar juego',
              style: TextStyle(
                color: CatalogoJuegosStyles.colorTexto,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: const Text(
          '¿Deseas desactivar este registro? El juego dejará de mostrarse en el catálogo sin borrarse físicamente.',
          style: TextStyle(
            color: CatalogoJuegosStyles.colorTextoSecundario,
          ),
        ),
        actions: [
          OutlinedButton(
            style: CatalogoJuegosStyles.botonSecundario,
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CatalogoJuegosStyles.colorPeligro,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            icon: const Icon(
              Icons.block_rounded,
              size: 18,
            ),
            label: const Text(
              'Desactivar',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final resultado = await controller.eliminarJuego(idJuego);

    if (!mounted) return;

    mostrarMensaje(
      resultado
          ? 'Juego desactivado correctamente.'
          : controller.error ?? 'No se pudo desactivar el juego.',
      esError: !resultado,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CatalogoJuegosStyles.colorFondo,
      padding: const EdgeInsets.all(24),
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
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
                  color: CatalogoJuegosStyles.colorSecundario
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: CatalogoJuegosStyles.colorSecundario
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sports_esports_rounded,
                      size: 14,
                      color: CatalogoJuegosStyles.colorSecundario,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'ENTRETENIMIENTO A BORDO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: CatalogoJuegosStyles.colorSecundario,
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
                          'Catálogo de juegos',
                          style: CatalogoJuegosStyles.titulo,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Administración de títulos interactivos y portadas multimedia',
                          style: CatalogoJuegosStyles.subtitulo,
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Actualizar catálogo',
                    onPressed: controller.cargando
                        ? null
                        : controller.cargarJuegos,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: CatalogoJuegosStyles.colorSecundario,
                    ),
                  ),

                  const SizedBox(width: 8),

                  ElevatedButton.icon(
                    style: CatalogoJuegosStyles.botonPrincipal,
                    onPressed: () => abrirFormulario(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Agregar juego',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // INDICADOR DE CARGA
              if (controller.cargando)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    color: CatalogoJuegosStyles.colorSecundario,
                    backgroundColor: CatalogoJuegosStyles.colorBorde,
                  ),
                ),

              // MENSAJE DE ERROR
              if (controller.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    controller.error!,
                    style: const TextStyle(
                      color: CatalogoJuegosStyles.colorPeligro,
                    ),
                  ),
                ),

              const SizedBox(height: 14),

              // TABLA CON DESPLAZAMIENTO VERTICAL Y HORIZONTAL
              Expanded(
                child: CatalogoJuegosTabla(
                  controller: controller,
                  onEditar: (juego) {
                    abrirFormulario(juego: juego);
                  },
                  onEliminar: confirmarEliminar,
                ),
              ),

              const SizedBox(height: 12),

              // TOTAL DE JUEGOS
              Text(
                'Total de juegos: ${controller.juegos.length}',
                style: CatalogoJuegosStyles.subtitulo,
              ),
            ],
          );
        },
      ),
    );
  }
}
