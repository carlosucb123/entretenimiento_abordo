import 'package:flutter/material.dart';

class ConsultarPasajerosStyles {
  // Paleta Negro, Morado y Azul Eléctrico
  static const Color fondo = Color(0xFF06070D);
  static const Color superficie = Color(0xFF0E111D);
  static const Color filaAlterna = Color(0xFF141829);
  static const Color principal = Color(0xFF7C3AED); // Morado vibrante
  static const Color secundario = Color(0xFF0EA5E9); // Azul eléctrico
  static const Color texto = Color(0xFFF8FAFC);
  static const Color textoSecundario = Color(0xFF94A3B8);
  static const Color borde = Color(0xFF1E243B);

  static const TextStyle titulo = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.3,
    color: texto,
  );

  static const TextStyle nombre = TextStyle(
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: texto,
  );

  static const TextStyle detalle = TextStyle(
    fontSize: 13.5,
    color: textoSecundario,
    height: 1.5,
  );

  static BoxDecoration tarjeta = BoxDecoration(
    color: superficie.withValues(alpha: 0.94),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: principal.withValues(alpha: 0.35),
      width: 1.2,
    ),
    boxShadow: [
      BoxShadow(
        color: principal.withValues(alpha: 0.14),
        blurRadius: 28,
        offset: const Offset(0, 10),
      ),
    ],
  );

  static BoxDecoration botonDegradado = BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [principal, Color(0xFF4F46E5), secundario],
    ),
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: principal.withValues(alpha: 0.35),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
  );
}