
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import 'peliculas.dart';
import 'estilo_peliculas.dart';

class DetallePeliculaPantalla extends StatefulWidget {
  final Pelicula pelicula;

  const DetallePeliculaPantalla({
    super.key,
    required this.pelicula,
  });

  @override
  State<DetallePeliculaPantalla> createState() =>
      _DetallePeliculaPantallaState();
}

class _DetallePeliculaPantallaState
    extends State<DetallePeliculaPantalla> {
  VideoPlayerController? _controller;

  bool _cargando = false;
  bool _videoListo = false;
  bool _haIniciado = false;
  bool _pantallaCompleta = false;

  String? _error;

  @override
  void initState() {
    super.initState();

    if (widget.pelicula.tieneVideoDisponible) {
      _prepararVideo();
    }
  }

  Future<void> _prepararVideo() async {
    if (_cargando || _videoListo) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.pelicula.urlCompletaVideo),
    );

    _controller = controller;

    try {
      await controller.initialize();
      await controller.pause();
      await controller.seekTo(Duration.zero);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _cargando = false;
        _videoListo = true;
      });
    } catch (e) {
      await controller.dispose();

      if (!mounted) return;

      _controller = null;

      setState(() {
        _cargando = false;
        _error = 'No se pudo cargar la película.';
      });
    }
  }

  Future<void> _reproducirPausar() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      setState(() {
        _haIniciado = true;
      });

      await controller.play();
    }

    if (mounted) setState(() {});
  }

  Future<void> _saltarSegundos(int segundos) async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final posicion = controller.value.position;
    final duracion = controller.value.duration;

    final nuevaPosicion = posicion + Duration(seconds: segundos);

    final posicionFinal = nuevaPosicion < Duration.zero
        ? Duration.zero
        : nuevaPosicion > duracion
            ? duracion
            : nuevaPosicion;

    await controller.seekTo(posicionFinal);
  }

  Future<void> _alternarPantallaCompleta() async {
    if (!_pantallaCompleta) {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
      );
    } else {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge,
      );
    }

    if (!mounted) return;

    setState(() {
      _pantallaCompleta = !_pantallaCompleta;
    });
  }

  String _formatearTiempo(Duration duracion) {
    final minutos = duracion.inMinutes;
    final segundos = duracion.inSeconds % 60;

    return '$minutos:${segundos.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_pantallaCompleta) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: _construirPantallaVideo(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: EstilosPeliculas.fondo,
      appBar: AppBar(
        backgroundColor: EstilosPeliculas.fondo,
        foregroundColor: Colors.white,
        title: const Text('Película'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // REPRODUCTOR CON CONTROLES SUPERPUESTOS
            _construirPantallaVideo(),

            const SizedBox(height: 22),

            Text(
              widget.pelicula.titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: EstilosPeliculas.primario,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.pelicula.categoria,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Descripción',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              widget.pelicula.descripcion.isNotEmpty
                  ? widget.pelicula.descripcion
                  : 'No hay descripción disponible.',
              style: const TextStyle(
                color: EstilosPeliculas.textoSecundario,
                fontSize: 15,
                height: 1.6,
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 15),
              Text(
                _error!,
                style: const TextStyle(
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _prepararVideo,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // PANTALLA DEL VÍDEO
  Widget _construirPantallaVideo() {
    final controller = _controller;

    return AspectRatio(
      aspectRatio: controller != null &&
              controller.value.isInitialized
          ? controller.value.aspectRatio
          : 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          color: Colors.black,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // IMAGEN DE ESPERA
              if (!_haIniciado)
                Positioned.fill(
                  child: Image.asset(
                    'images_entretenimiento_abordo/image 1.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const ColoredBox(
                        color: Colors.black,
                        child: Center(
                          child: Icon(
                            Icons.movie,
                            size: 65,
                            color: Colors.white54,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              // VÍDEO
              if (_haIniciado && controller != null)
                Positioned.fill(
                  child: VideoPlayer(controller),
                ),

              // CARGANDO
              if (_cargando)
                const CircularProgressIndicator(
                  color: Colors.white,
                ),

              // ERROR
              if (_error != null)
                const Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 50,
                ),

              // BOTÓN CENTRAL DE PLAY
              if (!_haIniciado && !_cargando && _error == null)
                IconButton(
                  onPressed: _videoListo
                      ? _reproducirPausar
                      : null,
                  iconSize: 75,
                  color: Colors.white,
                  icon: const Icon(
                    Icons.play_circle_fill,
                  ),
                ),

              // CONTROLES ENCIMA DEL VÍDEO
              if (_haIniciado && _videoListo)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 5,
                  child: _construirControles(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // CONTROLES SUPERPUESTOS
  Widget _construirControles() {
    final controller = _controller!;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final valor = controller.value;

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                colors: const VideoProgressColors(
                  playedColor: Color(0xFF7C3AED),
                  bufferedColor: Colors.white38,
                  backgroundColor: Colors.white24,
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatearTiempo(valor.position),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    _formatearTiempo(valor.duration),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Retroceder 10 segundos',
                    onPressed: () => _saltarSegundos(-10),
                    icon: const Icon(
                      Icons.replay_10_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  IconButton(
                    tooltip: 'Pausar o continuar',
                    onPressed: _reproducirPausar,
                    iconSize: 38,
                    color: Colors.white,
                    icon: Icon(
                      valor.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill,
                    ),
                  ),

                  IconButton(
                    tooltip: 'Avanzar 10 segundos',
                    onPressed: () => _saltarSegundos(10),
                    icon: const Icon(
                      Icons.forward_10_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  IconButton(
                    tooltip: 'Pantalla completa',
                    onPressed: _alternarPantallaCompleta,
                    icon: const Icon(
                      Icons.fullscreen,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
