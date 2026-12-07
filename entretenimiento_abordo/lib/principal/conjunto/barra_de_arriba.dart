import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class BarraDeArriba extends StatelessWidget {
  final String seccionActiva;
  final VoidCallback onInicio;
  final VoidCallback onPeliculas;
  final VoidCallback onMusica;
  final VoidCallback onVideojuegos;
  final VoidCallback onSalir;
  final TextEditingController? busquedaController;
  final ValueChanged<String>? onBuscar;

  const BarraDeArriba({
    super.key,
    required this.seccionActiva,
    required this.onInicio,
    required this.onPeliculas,
    required this.onMusica,
    required this.onVideojuegos,
    required this.onSalir,
    this.busquedaController,
    this.onBuscar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 35),
      decoration: const BoxDecoration(
        color: EstilosColores.fondoSecundario,
        border: Border(
          bottom: BorderSide(color: EstilosColores.bordes, width: 1),
        ),
      ),
      child: Row(
        children: [
          // LOGO
          Image.asset(
            'images_entretenimiento_abordo/logo_2.png',
            height: 36,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 40),

          // BOTONES DE NAVEGACIÓN
          _botonMenu(titulo: 'Inicio', alPresionar: onInicio),
          const SizedBox(width: 12),
          _botonMenu(titulo: 'Películas', alPresionar: onPeliculas),
          const SizedBox(width: 12),
          _botonMenu(titulo: 'Música', alPresionar: onMusica),
          const SizedBox(width: 12),
          _botonMenu(titulo: 'Videojuegos', alPresionar: onVideojuegos),

          const Spacer(),

          // BARRA DE BÚSQUEDA
          SizedBox(
            width: 260,
            height: 38,
            child: TextField(
              controller: busquedaController,
              onChanged: onBuscar,
              style: EstiloColoresLetras.normal.copyWith(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Buscar películas, música...',
                hintStyle: EstiloColoresLetras.descripcion.copyWith(
                  fontSize: 12,
                  color: EstilosColores.textoGris.withOpacity(0.6),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: EstilosColores.textoGris,
                  size: 18,
                ),
                filled: true,
                fillColor: EstilosColores.fondoCampo,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: EstilosColores.bordes),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: EstilosColores.primario),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // BOTÓN SALIR
          OutlinedButton(
            onPressed: onSalir,
            style: OutlinedButton.styleFrom(
              backgroundColor: EstilosColores.fondoCampo,
              side: const BorderSide(color: EstilosColores.bordes),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              'Salir',
              style: EstiloColoresLetras.normal.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botonMenu({
    required String titulo,
    required VoidCallback alPresionar,
  }) {
    final bool activo = seccionActiva == titulo;

    return InkWell(
      onTap: alPresionar,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: activo ? EstilosColores.primario : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          titulo,
          style: EstiloColoresLetras.normal.copyWith(
            fontSize: 13,
            fontWeight: activo ? FontWeight.bold : FontWeight.w500,
            color: activo
                ? EstilosColores.textoBlanco
                : EstilosColores.textoGris,
          ),
        ),
      ),
    );
  }
}