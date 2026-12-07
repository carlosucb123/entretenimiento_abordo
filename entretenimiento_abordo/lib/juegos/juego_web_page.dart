
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

class JuegoWebPage extends StatefulWidget {
  final String titulo;
  final String urlJuego;

  const JuegoWebPage({
    super.key,
    required this.titulo,
    required this.urlJuego,
  });

  @override
  State<JuegoWebPage> createState() => _JuegoWebPageState();
}

class _JuegoWebPageState extends State<JuegoWebPage> {
  static int _contadorVistas = 0;

  late final String _viewType;

  @override
  void initState() {
    super.initState();

    // Cada juego tendrá un identificador único para su iframe.
    _viewType = 'juego-web-${_contadorVistas++}';

    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..src = widget.urlJuego
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%'
          ..allowFullscreen = true
          ..allow = 'autoplay; fullscreen; gamepad';

        return iframe;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver a Juegos',
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SizedBox.expand(
        child: HtmlElementView(
          viewType: _viewType,
        ),
      ),
    );
  }
}
