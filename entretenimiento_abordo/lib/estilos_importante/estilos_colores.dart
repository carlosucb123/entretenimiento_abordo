
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';
import 'package:flutter/material.dart';
import 'estilos_colores.dart';

class EstiloColoresLetras {
  static const String fuente = 'Montserrat';

  static const TextStyle titulo = TextStyle(
    fontFamily: fuente,
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: EstilosColores.textoBlanco,
  );

  static const TextStyle subtitulo = TextStyle(
    fontFamily: fuente,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: EstilosColores.textoBlanco,
  );

  static const TextStyle normal = TextStyle(
    fontFamily: fuente,
    fontSize: 14,
    color: EstilosColores.textoBlanco,
  );

  static const TextStyle descripcion = TextStyle(
    fontFamily: fuente,
    fontSize: 13,
    color: EstilosColores.textoGris,
  );

  static const TextStyle boton = TextStyle(
    fontFamily: fuente,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: EstilosColores.fondo,
  );
}
 