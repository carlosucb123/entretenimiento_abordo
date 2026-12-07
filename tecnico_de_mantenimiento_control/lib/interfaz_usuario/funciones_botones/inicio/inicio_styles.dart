import 'package:flutter/material.dart';

class InicioStyles {
  // Paleta principal unificada (Dark Mode)
  static const Color fondo = Color(0xFF06070D);
  static const Color superficie = Color(0xFF0E111D);
  static const Color superficieAlterna = Color(0xFF141829);
  static const Color principal = Color(0xFF7C3AED);
  static const Color azul = Color(0xFF0EA5E9);
  static const Color texto = Color(0xFFF8FAFC);
  static const Color secundario = Color(0xFF94A3B8);
  static const Color borde = Color(0xFF1E243B);
  static const Color verde = Color(0xFF10B981);
  static const Color rojo = Color(0xFFF43F5E);

  // Degradado principal del banner de presentación
  static const LinearGradient degradado = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4C1D95),
      principal,
      azul,
    ],
  );

  // Tipografía
  static TextStyle titulo({double size = 20}) {
    return TextStyle(
      fontSize: size,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.3,
      color: texto,
    );
  }

  static const TextStyle descripcion = TextStyle(
    fontSize: 13.5,
    height: 1.5,
    color: secundario,
  );

  // Decoración de tarjetas y contenedores
  static BoxDecoration tarjeta({Color? colorBorde}) {
    return BoxDecoration(
      color: superficie,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: colorBorde ?? principal.withValues(alpha: 0.32),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: principal.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  // Contenedor translúcido para íconos
  static BoxDecoration icono(Color color) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: color.withValues(alpha: 0.35),
      ),
    );
  }
}