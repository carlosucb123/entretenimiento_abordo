import 'package:flutter/material.dart';

class RegistrarPasajerosStyles {
  // Paleta Negro, Morado y Azul Eléctrico (sincronizada con el sistema)
  static const Color background = Color(0xFF06070D);
  static const Color surface = Color(0xFF0E111D);
  static const Color inputFill = Color(0xFF141829);
  static const Color primary = Color(0xFF7C3AED); // Morado vibrante
  static const Color secondary = Color(0xFF0EA5E9); // Azul eléctrico
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color border = Color(0xFF1E243B);

  static BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: surface.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: primary.withValues(alpha: 0.35),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.14),
          blurRadius: 30,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }

  static InputDecoration campo(
    String etiqueta,
    IconData icono, {
    String? hint,
  }) {
    return InputDecoration(
      labelText: etiqueta,
      hintText: hint,
      labelStyle: const TextStyle(
        color: textSecondary,
        fontSize: 14,
      ),
      floatingLabelStyle: const TextStyle(
        color: secondary,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: TextStyle(
        color: textSecondary.withValues(alpha: 0.45),
        fontSize: 13,
      ),
      prefixIcon: Icon(icono, color: secondary, size: 21),
      filled: true,
      fillColor: inputFill,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: border, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: secondary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFF43F5E), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFF43F5E), width: 1.8),
      ),
    );
  }

  static BoxDecoration buttonGradientDecoration({required bool disabled}) {
    return BoxDecoration(
      gradient: disabled
          ? LinearGradient(
              colors: [
                primary.withValues(alpha: 0.4),
                secondary.withValues(alpha: 0.4),
              ],
            )
          : const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [primary, Color(0xFF4F46E5), secondary],
            ),
      borderRadius: BorderRadius.circular(14),
      boxShadow: disabled
          ? []
          : [
              BoxShadow(
                color: primary.withValues(alpha: 0.38),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
    );
  }

  static ButtonStyle transparentButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 54),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}