import 'package:flutter/material.dart';

class LoginStyles {
  // Paleta Negro, Morado y Azul Eléctrico
  static const Color background = Color(0xFF06070D);
  static const Color surface = Color(0xFF0E111D);
  static const Color inputFill = Color(0xFF141829);
  static const Color primary = Color(0xFF7C3AED); // Morado vibrante
  static const Color secondary = Color(0xFF0EA5E9); // Azul eléctrico
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color borderSubtle = Color(0xFF1E243B);

  static BoxDecoration backgroundDecoration() {
    return const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(-0.4, -0.6),
        radius: 1.3,
        colors: [
          Color(0xFF1A103C),
          Color(0xFF080C1A),
          background,
        ],
      ),
    );
  }

  static BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: surface.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: primary.withValues(alpha: 0.35),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.18),
          blurRadius: 36,
          spreadRadius: -4,
          offset: const Offset(0, 14),
        ),
        BoxShadow(
          color: secondary.withValues(alpha: 0.10),
          blurRadius: 24,
          offset: const Offset(0, -4),
        ),
      ],
    );
  }

  static BoxDecoration logoBadgeDecoration() {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary],
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.45),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  static InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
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
      prefixIcon: Icon(
        icon,
        color: secondary,
        size: 21,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderSubtle, width: 1.2),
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
                color: primary.withValues(alpha: 0.4),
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