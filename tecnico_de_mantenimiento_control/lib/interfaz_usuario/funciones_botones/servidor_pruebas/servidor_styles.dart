
import 'package:flutter/material.dart';

class ServidorStyles {
  static const Color fondo = Color(0xFF0B1120);
  static const Color principal = Color(0xFF3B82F6);
  static const Color secundario = Color(0xFF94A3B8);
  static const Color texto = Color(0xFFF1F5F9);
  static const Color colorTarjeta = Color(0xFF172033);
  static const Color borde = Color(0xFF293548);

  static BoxDecoration tarjetaDecoration() {
    return BoxDecoration(
      color: colorTarjeta,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borde),
    );
  }
}
