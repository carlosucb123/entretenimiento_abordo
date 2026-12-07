
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

class GameCenterPage extends StatefulWidget {
  const GameCenterPage({super.key});

  @override
  State<GameCenterPage> createState() => _GameCenterPageState();
}

class _GameCenterPageState extends State<GameCenterPage> {
  static const String _viewType = 'game-center-iframe';

  // Evita registrar el mismo iframe varias veces.
  static bool _registrado = false;

  @override
  void initState() {
    super.initState();

    if (!_registrado) {
      ui_web.platformViewRegistry.registerViewFactory(
        _viewType,
        (int viewId) {
          final iframe = html.IFrameElement()
            ..src = 'http://127.0.0.1:8090/'
            ..style.border = '0'
            ..style.width = '100%'
            ..style.height = '100%'
            ..allowFullscreen = true;

          return iframe;
        },
      );

      _registrado = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GAME CENTER'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver',
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: const SizedBox.expand(
        child: HtmlElementView(
          viewType: _viewType,
        ),
      ),
    );
  }
}
