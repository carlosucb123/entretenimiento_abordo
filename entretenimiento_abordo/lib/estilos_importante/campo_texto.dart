import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final IconData icono;
  final bool ocultarTexto;

  const CampoTexto({
    super.key,
    required this.controller,
    required this.etiqueta,
    required this.icono,
    this.ocultarTexto = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: ocultarTexto,
      style: EstiloColoresLetras.normal,
      decoration: InputDecoration(
        hintText: etiqueta,
        hintStyle: EstiloColoresLetras.descripcion.copyWith(
          color: EstilosColores.textoGris.withOpacity(0.6),
        ),
        filled: true,
        fillColor: EstilosColores.fondoCampo,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        prefixIcon: Icon(
          icono,
          color: EstilosColores.primario,
          size: 20,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: EstilosColores.bordes,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: EstilosColores.primario,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}