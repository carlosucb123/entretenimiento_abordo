
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ReproductorPelicula extends StatefulWidget {
  final String urlVideo;
  final String titulo;

  const ReproductorPelicula({
    super.key,
    required this.urlVideo,
    required this.titulo,
  });

  @override
  State<ReproductorPelicula> createState() =>
      _ReproductorPeliculaState();
}

class _ReproductorPeliculaState
    extends State<ReproductorPelicula> {
  late VideoPlayerController _controller;

  bool _inicializado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _iniciarVideo();
  }

  Future<void> _iniciarVideo() async {
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.urlVideo),
    );

    try {
      await _controller.initialize();

      if (!mounted) return;

      setState(() {
        _inicializado = true;
      });

      await _controller.play();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudo reproducir el video: $e';
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.titulo),
      ),
      body: Center(
        child: _error != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            : !_inicializado
                ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AspectRatio(
                        aspectRatio:
                            _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      ),
                      const SizedBox(height: 20),

                      VideoProgressIndicator(
                        _controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: Colors.red,
                          bufferedColor: Colors.grey,
                          backgroundColor: Colors.white24,
                        ),
                      ),

                      const SizedBox(height: 15),

                      IconButton(
                        iconSize: 55,
                        color: Colors.white,
                        onPressed: () {
                          setState(() {
                            if (_controller.value.isPlaying) {
                              _controller.pause();
                            } else {
                              _controller.play();
                            }
                          });
                        },
                        icon: Icon(
                          _controller.value.isPlaying
                              ? Icons.pause_circle
                              : Icons.play_circle,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
