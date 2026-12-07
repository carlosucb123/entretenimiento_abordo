
import 'package:flutter/material.dart';

class CatalogoMusicaStyles {
  static const Color colorFondo = Color(0xFF06070D);
  static const Color colorSuperficie = Color(0xFF0E111D);
  static const Color colorFilaAlterna = Color(0xFF141829);
  static const Color colorPrincipal = Color(0xFF7C3AED);
  static const Color colorSecundario = Color(0xFF0EA5E9);
  static const Color colorTexto = Color(0xFFF8FAFC);
  static const Color colorTextoSecundario = Color(0xFF94A3B8);
  static const Color colorBorde = Color(0xFF1E243B);
  static const Color colorExito = Color(0xFF10B981);
  static const Color colorPeligro = Color(0xFFF43F5E);

  static const TextStyle titulo = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.3,
    color: colorTexto,
  );

  static const TextStyle subtitulo = TextStyle(
    fontSize: 14,
    color: colorTextoSecundario,
  );

  static const TextStyle tituloSeccion = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: colorTexto,
  );

  static const TextStyle etiqueta = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: colorTexto,
  );

  static InputDecoration decoracionCampo({
    required String etiqueta,
    required IconData icono,
    String? ayuda,
  }) {
    return InputDecoration(
      labelText: etiqueta,
      hintText: ayuda,
      labelStyle: const TextStyle(
        color: colorTextoSecundario,
        fontSize: 14,
      ),
      floatingLabelStyle: const TextStyle(
        color: colorSecundario,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: TextStyle(
        color: colorTextoSecundario.withValues(alpha: 0.45),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icono,
        color: colorSecundario,
        size: 20,
      ),
      filled: true,
      fillColor: colorFilaAlterna,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: colorBorde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: colorBorde,
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: colorSecundario,
          width: 1.8,
        ),
      ),
    );
  }

  static final ButtonStyle botonPrincipal = ElevatedButton.styleFrom(
    backgroundColor: colorPrincipal,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 15,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );

  static final ButtonStyle botonSecundario = OutlinedButton.styleFrom(
    foregroundColor: colorTextoSecundario,
    side: const BorderSide(
      color: colorBorde,
      width: 1.2,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 15,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );

  static final BoxDecoration decoracionArchivo = BoxDecoration(
    color: colorFilaAlterna,
    border: Border.all(
      color: colorBorde,
      width: 1.2,
    ),
    borderRadius: BorderRadius.circular(12),
  );

  static final BoxDecoration decoracionTarjeta = BoxDecoration(
    color: colorSuperficie,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: colorPrincipal.withValues(alpha: 0.35),
      width: 1.2,
    ),
    boxShadow: [
      BoxShadow(
        color: colorPrincipal.withValues(alpha: 0.14),
        blurRadius: 28,
        offset: const Offset(0, 10),
      ),
    ],
  );
}
