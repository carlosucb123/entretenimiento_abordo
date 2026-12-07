
import 'package:flutter/material.dart';

class EstilosPeliculas {
  static const Color fondo = Color(0xFF101014);
  static const Color tarjeta = Color(0xFF1D1D24);
  static const Color primario = Color(0xFF8B5CF6);
  static const Color texto = Colors.white;
  static const Color textoSecundario = Color(0xFFB8B8C2);
  static const Color disponible = Color(0xFF22C55E);
  static const Color noDisponible = Color(0xFFEF4444);

  static InputDecoration buscador() {
    return InputDecoration(
      hintText: 'Buscar una película...',
      hintStyle: const TextStyle(
        color: textoSecundario,
      ),
      prefixIcon: const Icon(
        Icons.search,
        color: primario,
      ),
      filled: true,
      fillColor: tarjeta,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primario,
          width: 1.5,
        ),
      ),
    );
  }

  static const TextStyle titulo = TextStyle(
    color: texto,
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle subtitulo = TextStyle(
    color: textoSecundario,
    fontSize: 14,
  );
}
