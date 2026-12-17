
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class JuegoWebPage extends StatefulWidget {
  final String titulo;
  final String url;

  const JuegoWebPage({
    super.key,
    required this.titulo,
    required this.url,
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

    _contadorVistas++;
    _viewType = 'juego-web-view-$_contadorVistas';

    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..src = widget.url
          ..style.border = 'none'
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
      backgroundColor: EstilosColores.fondo,
      appBar: AppBar(
        backgroundColor: EstilosColores.fondoSecundario,
        foregroundColor: EstilosColores.textoBlanco,
        title: Text(
          widget.titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          tooltip: 'Volver al catálogo',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: HtmlElementView(
              viewType: _viewType,
            ),
          ),
        ],
      ),
    );
  }
}
