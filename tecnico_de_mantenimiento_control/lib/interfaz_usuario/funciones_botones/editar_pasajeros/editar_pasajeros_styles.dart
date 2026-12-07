import 'package:flutter/material.dart';

class EditarPasajerosStyles {
  // Paleta Negro, Morado y Azul Eléctrico
  static const Color fondo = Color(0xFF06070D);
  static const Color superficie = Color(0xFF0E111D);
  static const Color filaAlterna = Color(0xFF141829);
  static const Color principal = Color(0xFF7C3AED); // Morado vibrante
  static const Color secundario = Color(0xFF0EA5E9); // Azul eléctrico
  static const Color texto = Color(0xFFF8FAFC);
  static const Color textoSecundario = Color(0xFF94A3B8);
  static const Color borde = Color(0xFF1E243B);
  static const Color peligro = Color(0xFFF43F5E);

  static const TextStyle titulo = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.3,
    color: texto,
  );

  static const TextStyle detalle = TextStyle(
    fontSize: 13.5,
    color: textoSecundario,
  );

  static const TextStyle encabezado = TextStyle(
    color: secundario,
    fontWeight: FontWeight.bold,
    fontSize: 13.5,
    letterSpacing: 0.5,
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

  static InputDecoration campoDialogo({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textoSecundario, fontSize: 14),
      floatingLabelStyle: const TextStyle(
        color: secundario,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, color: secundario, size: 20),
      filled: true,
      fillColor: filaAlterna,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borde, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: secundario, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: peligro, width: 1.2),
      ),
    );
  }
}