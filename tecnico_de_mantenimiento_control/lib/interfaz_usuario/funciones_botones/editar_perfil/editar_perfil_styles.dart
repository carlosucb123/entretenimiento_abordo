
import 'package:flutter/material.dart';

class EditarPerfilStyles {
  static const Color fondo = Color(0xFF0B1120);
  static const Color tarjeta = Color(0xFF172033);
  static const Color principal = Color(0xFF2563EB);
  static const Color texto = Color(0xFFF1F5F9);
  static const Color secundario = Color(0xFF94A3B8);
  static const Color borde = Color(0xFF293548);

  static BoxDecoration tarjetaDecoration() {
    return BoxDecoration(
      color: tarjeta,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: borde),
    );
  }

  static TextStyle titulo = const TextStyle(
    color: texto,
    fontSize: 25,
    fontWeight: FontWeight.bold,
  );

  static TextStyle subtitulo = const TextStyle(
    color: secundario,
    fontSize: 14,
  );

  static TextStyle etiqueta = const TextStyle(
    color: secundario,
    fontSize: 12,
  );

  static TextStyle valor = const TextStyle(
    color: texto,
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  static ButtonStyle botonPrincipal = ElevatedButton.styleFrom(
    backgroundColor: principal,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );
}
