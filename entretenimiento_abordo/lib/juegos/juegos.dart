
import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/juegos/juegos_servicios.dart';

class Juegos extends StatelessWidget {
  final String token;

  const Juegos({
    super.key,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    return JuegosServicios(
      token: token,
    );
  }
}
