
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'catalogo_musica_controller.dart';
import 'catalogo_musica_styles.dart';

class CatalogoMusicaFormulario extends StatelessWidget {
  final CatalogoMusicaController controller;
  final TextEditingController nombreController;
  final TextEditingController artistasController;
  final TextEditingController albumController;
  final Map<String, dynamic>? musicaEditando;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;

  const CatalogoMusicaFormulario({
    super.key,
    required this.controller,
    required this.nombreController,
    required this.artistasController,
    required this.albumController,
    required this.musicaEditando,
    required this.onGuardar,
    required this.onCancelar,
  });

  bool _disponible(dynamic valor) => valor == true;

  String _nombreArchivo(dynamic ruta) {
    if (ruta == null) return '';
    return ruta.toString().split('/').last;
  }

  @override
  Widget build(BuildContext context) {
    final editando = musicaEditando != null;

    final portadaActual =
        musicaEditando?['portada']?.toString() ?? '';

    final tienePortadaActual =
        _disponible(musicaEditando?['portada_disponible']);

    final tieneMp3Actual =
        _disponible(musicaEditando?['mp3_disponible']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: CatalogoMusicaStyles.decoracionTarjeta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ENCABEZADO
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      CatalogoMusicaStyles.colorPrincipal,
                      CatalogoMusicaStyles.colorSecundario,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.library_music_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                editando
                    ? 'Editar canción'
                    : 'Registrar nueva canción',
                style: CatalogoMusicaStyles.tituloSeccion,
              ),
            ],
          ),

          const SizedBox(height: 22),

          // NOMBRE
          TextField(
            controller: nombreController,
            style: const TextStyle(
              color: CatalogoMusicaStyles.colorTexto,
            ),
            decoration: CatalogoMusicaStyles.decoracionCampo(
              etiqueta: 'Nombre de la canción',
              icono: Icons.music_note_rounded,
            ),
          ),

          const SizedBox(height: 16),

          // ARTISTAS
          TextField(
            controller: artistasController,
            style: const TextStyle(
              color: CatalogoMusicaStyles.colorTexto,
            ),
            decoration: CatalogoMusicaStyles.decoracionCampo(
              etiqueta: 'Artistas',
              icono: Icons.person_outline_rounded,
              ayuda: 'Ejemplo: Artista 1, Artista 2',
            ),
          ),

          const SizedBox(height: 16),

          // ÁLBUM
          TextField(
            controller: albumController,
            style: const TextStyle(
              color: CatalogoMusicaStyles.colorTexto,
            ),
            decoration: CatalogoMusicaStyles.decoracionCampo(
              etiqueta: 'Álbum',
              icono: Icons.album_outlined,
            ),
          ),

          const SizedBox(height: 22),

          // ARCHIVO MP3
          const Text(
            'Archivo de audio MP3',
            style: CatalogoMusicaStyles.etiqueta,
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: CatalogoMusicaStyles.decoracionArchivo,
            child: Row(
              children: [
                const Icon(
                  Icons.audio_file_rounded,
                  color: CatalogoMusicaStyles.colorSecundario,
                  size: 26,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    controller.archivoMp3?.name ??
                        (editando
                            ? (tieneMp3Actual
                                ? 'MP3 actual: ${_nombreArchivo(musicaEditando?['archivo_mp3'])}'
                                : 'Esta canción no tiene MP3 registrado')
                            : 'Ningún archivo seleccionado'),
                    style: const TextStyle(
                      color: CatalogoMusicaStyles.colorTexto,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(width: 8),

                OutlinedButton.icon(
                  onPressed: controller.registrando
                      ? null
                      : controller.seleccionarMp3,
                  icon: const Icon(Icons.audio_file_rounded),
                  label: const Text('Cambiar MP3'),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              editando
                  ? 'Si no seleccionas otro MP3, se conserva el audio actual.'
                  : 'Selecciona el archivo MP3 de la canción.',
              style: const TextStyle(
                fontSize: 12,
                color: CatalogoMusicaStyles.colorTextoSecundario,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // PORTADA
          const Text(
            'Portada de la canción',
            style: CatalogoMusicaStyles.etiqueta,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _construirVistaPreviaPortada(
                  editando: editando,
                  tienePortadaActual: tienePortadaActual,
                  portadaActual: portadaActual,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.archivoPortada?.name ??
                          (editando && tienePortadaActual
                              ? _nombreArchivo(portadaActual)
                              : 'Ninguna portada seleccionada'),
                      style: const TextStyle(
                        color: CatalogoMusicaStyles.colorTexto,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 10),

                    OutlinedButton.icon(
                      onPressed: controller.registrando
                          ? null
                          : controller.seleccionarPortada,
                      icon: const Icon(Icons.image_rounded),
                      label: const Text('Seleccionar portada'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (editando)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Si no seleccionas otra portada, se conserva la actual.',
                style: TextStyle(
                  fontSize: 12,
                  color: CatalogoMusicaStyles.colorTextoSecundario,
                ),
              ),
            ),

          // ERRORES
          if (controller.error != null) ...[
            const SizedBox(height: 18),
            Text(
              controller.error!,
              style: const TextStyle(
                color: CatalogoMusicaStyles.colorPeligro,
              ),
            ),
          ],

          const SizedBox(height: 22),

          // BOTONES
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed:
                    controller.registrando ? null : onGuardar,
                icon: controller.registrando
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
                  controller.registrando
                      ? 'Procesando...'
                      : editando
                          ? 'Actualizar canción'
                          : 'Registrar canción',
                ),
                style: CatalogoMusicaStyles.botonPrincipal,
              ),

              OutlinedButton.icon(
                onPressed:
                    controller.registrando ? null : onCancelar,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Cancelar'),
                style: CatalogoMusicaStyles.botonSecundario,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // VISTA PREVIA DE PORTADA
  Widget _construirVistaPreviaPortada({
    required bool editando,
    required bool tienePortadaActual,
    required String portadaActual,
  }) {
    final archivoSeleccionado = controller.archivoPortada;

    if (archivoSeleccionado != null) {
      return FutureBuilder<List<int>>(
        future: archivoSeleccionado.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Image.memory(
              Uint8List.fromList(snapshot.data!),
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _sinPortada(),
            );
          }

          if (snapshot.hasError) {
            return _sinPortada();
          }

          return _cargandoPortada();
        },
      );
    }

    if (editando &&
        tienePortadaActual &&
        portadaActual.isNotEmpty) {
      return Image.network(
        'http://192.168.184.11:8097$portadaActual',
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _sinPortada(),
      );
    }

    return _sinPortada();
  }

  Widget _cargandoPortada() {
    return Container(
      width: 100,
      height: 100,
      color: CatalogoMusicaStyles.colorFilaAlterna,
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: CatalogoMusicaStyles.colorSecundario,
        ),
      ),
    );
  }

  Widget _sinPortada() {
    return Container(
      width: 100,
      height: 100,
      color: CatalogoMusicaStyles.colorFilaAlterna,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 40,
        color: CatalogoMusicaStyles.colorTextoSecundario,
      ),
    );
  }
}
