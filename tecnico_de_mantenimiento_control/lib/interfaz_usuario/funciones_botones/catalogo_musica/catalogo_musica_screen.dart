
import 'package:flutter/material.dart';

import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

import 'catalogo_musica_controller.dart';
import 'catalogo_musica_formulario.dart';
import 'catalogo_musica_styles.dart';
import 'catalogo_musica_tabla.dart';

class CatalogoMusicaScreen extends StatefulWidget {
  const CatalogoMusicaScreen({super.key});

  @override
  State<CatalogoMusicaScreen> createState() =>
      _CatalogoMusicaScreenState();
}

class _CatalogoMusicaScreenState extends State<CatalogoMusicaScreen> {
  late final CatalogoMusicaController _controller;

  final nombreController = TextEditingController();
  final artistasController = TextEditingController();
  final albumController = TextEditingController();

  final _scrollVerticalController = ScrollController();
  final _scrollHorizontalController = ScrollController();

  bool mostrarFormulario = false;
  Map<String, dynamic>? musicaEditando;

  @override
  void initState() {
    super.initState();

    final token = LoginController.tokenTecnico ?? '';

    _controller = CatalogoMusicaController(token: token);

    if (token.isNotEmpty) {
      _controller.cargarMusicas();
    }
  }

  @override
  void dispose() {
    nombreController.dispose();
    artistasController.dispose();
    albumController.dispose();
    _scrollVerticalController.dispose();
    _scrollHorizontalController.dispose();
    _controller.dispose();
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
            ? CatalogoMusicaStyles.colorPeligro
            : CatalogoMusicaStyles.colorExito,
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

  String _mostrarArtistas(dynamic artistas) {
    if (artistas is List) return artistas.join(', ');
    return artistas?.toString() ?? '';
  }

  void abrirFormulario() {
    nombreController.clear();
    artistasController.clear();
    albumController.clear();

    musicaEditando = null;
    _controller.limpiarArchivos();

    setState(() {
      mostrarFormulario = true;
    });
  }

  void editarMusica(Map<String, dynamic> musica) {
    nombreController.text = musica['nombre']?.toString() ?? '';
    artistasController.text = _mostrarArtistas(musica['artistas']);
    albumController.text = musica['album']?.toString() ?? '';

    musicaEditando = musica;
    _controller.limpiarArchivos();

    setState(() {
      mostrarFormulario = true;
    });
  }

  void cancelarFormulario() {
    nombreController.clear();
    artistasController.clear();
    albumController.clear();

    musicaEditando = null;
    _controller.limpiarArchivos();

    setState(() {
      mostrarFormulario = false;
    });
  }

  Future<void> guardarMusica() async {
    bool correcto;

    if (musicaEditando != null) {
      final idMusica = int.tryParse(
        musicaEditando!['id_musica'].toString(),
      );

      if (idMusica == null) {
        mostrarMensaje(
          'No se pudo identificar la canción.',
          esError: true,
        );
        return;
      }

      correcto = await _controller.actualizarMusica(
        idMusica: idMusica,
        nombre: nombreController.text,
        artistas: artistasController.text,
        album: albumController.text,
      );
    } else {
      correcto = await _controller.registrarMusica(
        nombre: nombreController.text,
        artistas: artistasController.text,
        album: albumController.text,
      );
    }

    if (!mounted) return;

    if (correcto) {
      final estabaEditando = musicaEditando != null;

      cancelarFormulario();

      mostrarMensaje(
        estabaEditando
            ? 'Canción actualizada correctamente.'
            : 'Canción registrada correctamente.',
      );
    } else {
      mostrarMensaje(
        _controller.error ?? 'No se pudo guardar la canción.',
        esError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scrollbar(
          controller: _scrollVerticalController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollVerticalController,
            primary: false,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CatalogoMusicaStyles.colorSecundario
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: CatalogoMusicaStyles.colorSecundario
                          .withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.graphic_eq_rounded,
                        size: 14,
                        color: CatalogoMusicaStyles.colorSecundario,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'MULTIMEDIA A BORDO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: CatalogoMusicaStyles.colorSecundario,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Catálogo de música',
                            style: CatalogoMusicaStyles.titulo,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Administración de canciones y archivos multimedia',
                            style: CatalogoMusicaStyles.subtitulo,
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: mostrarFormulario ? null : abrirFormulario,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
                        'Agregar música',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: CatalogoMusicaStyles.botonPrincipal,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                if (mostrarFormulario)
                  CatalogoMusicaFormulario(
                    controller: _controller,
                    nombreController: nombreController,
                    artistasController: artistasController,
                    albumController: albumController,
                    musicaEditando: musicaEditando,
                    onGuardar: guardarMusica,
                    onCancelar: cancelarFormulario,
                  ),

                const SizedBox(height: 26),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Canciones registradas',
                        style: CatalogoMusicaStyles.tituloSeccion,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Actualizar catálogo',
                      onPressed: _controller.cargando
                          ? null
                          : _controller.cargarMusicas,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: CatalogoMusicaStyles.colorSecundario,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                CatalogoMusicaTabla(
                  controller: _controller,
                  scrollController: _scrollHorizontalController,
                  onEditar: editarMusica,
                  onActualizar: () => _controller.cargarMusicas(),
                ),

                const SizedBox(height: 14),

                Text(
                  'Total de canciones: ${_controller.musicas.length}',
                  style: CatalogoMusicaStyles.subtitulo,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
