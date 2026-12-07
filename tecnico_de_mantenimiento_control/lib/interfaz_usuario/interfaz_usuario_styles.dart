import 'package:flutter/material.dart';

class InterfazUsuarioStyles {
  // Paleta Negro, Morado y Azul Eléctrico (sincronizada con LoginStyles)
  static const Color background = Color(0xFF06070D);
  static const Color sidebar = Color(0xFF0A0D18);
  static const Color surface = Color(0xFF0E111D);
  static const Color surfaceLight = Color(0xFF141829);
  static const Color primary = Color(0xFF7C3AED); // Morado vibrante
  static const Color secondary = Color(0xFF0EA5E9); // Azul eléctrico
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color borderSubtle = Color(0xFF1E243B);

  static BoxDecoration backgroundDecoration() {
    return const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0.5, -0.6),
        radius: 1.4,
        colors: [
          Color(0xFF150E30),
          Color(0xFF080B16),
          background,
        ],
      ),
    );
  }

  static BoxDecoration sidebarDecoration() {
    return BoxDecoration(
      color: sidebar,
      border: Border(
        right: BorderSide(
          color: primary.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.45),
          blurRadius: 20,
          offset: const Offset(4, 0),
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
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.45),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  static BoxDecoration selectedItemDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          primary.withValues(alpha: 0.28),
          secondary.withValues(alpha: 0.14),
        ],
      ),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: secondary.withValues(alpha: 0.45),
        width: 1.1,
      ),
    );
  }

  static BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: surface.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: primary.withValues(alpha: 0.3),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.12),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static BoxDecoration infoBannerDecoration() {
    return BoxDecoration(
      color: surfaceLight,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: secondary.withValues(alpha: 0.28),
        width: 1.1,
      ),
    );
  }

  static TextStyle titleStyle() {
    return const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.3,
      color: textPrimary,
    );
  }

  static ButtonStyle buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}