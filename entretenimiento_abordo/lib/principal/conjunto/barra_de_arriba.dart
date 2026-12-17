
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class BarraDeArriba extends StatelessWidget {
  final String seccionActiva;

  final VoidCallback onInicio;
  final VoidCallback onPeliculas;
  final VoidCallback onMusica;
  final VoidCallback onVideojuegos;

  final TextEditingController? busquedaController;
  final ValueChanged<String>? onBuscar;

  const BarraDeArriba({
    super.key,
    required this.seccionActiva,
    required this.onInicio,
    required this.onPeliculas,
    required this.onMusica,
    required this.onVideojuegos,
    this.busquedaController,
    this.onBuscar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: EstilosColores.fondoSecundario,
        border: Border(
          bottom: BorderSide(
            color: EstilosColores.bordes,
            width: 1,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Pantallas pequeñas: barra en dos filas.
          if (constraints.maxWidth < 850) {
            return Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      'images_entretenimiento_abordo/logo_2.png',
                      height: 32,
                      fit: BoxFit.contain,
                    ),
                    const Spacer(),
                    _botonMenu(
                      titulo: 'Inicio',
                      alPresionar: onInicio,
                    ),
                    _botonMenu(
                      titulo: 'Películas',
                      alPresionar: onPeliculas,
                    ),
                    _botonMenu(
                      titulo: 'Música',
                      alPresionar: onMusica,
                    ),
                    _botonMenu(
                      titulo: 'Videojuegos',
                      alPresionar: onVideojuegos,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buscador(),
              ],
            );
          }

          // Pantallas grandes: barra en una fila.
          return Row(
            children: [
              Image.asset(
                'images_entretenimiento_abordo/logo_2.png',
                height: 36,
                fit: BoxFit.contain,
              ),

              const SizedBox(width: 20),

              _botonMenu(
                titulo: 'Inicio',
                alPresionar: onInicio,
              ),
              _botonMenu(
                titulo: 'Películas',
                alPresionar: onPeliculas,
              ),
              _botonMenu(
                titulo: 'Música',
                alPresionar: onMusica,
              ),
              _botonMenu(
                titulo: 'Videojuegos',
                alPresionar: onVideojuegos,
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _buscador(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buscador() {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: busquedaController,
        onChanged: onBuscar,
        textInputAction: TextInputAction.search,
        style: EstiloColoresLetras.normal.copyWith(
          fontSize: 13,
        ),
        decoration: InputDecoration(
          hintText: 'Buscar películas, música o juegos...',
          hintStyle: EstiloColoresLetras.descripcion.copyWith(
            fontSize: 11,
            color: EstilosColores.textoGris.withOpacity(0.7),
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: EstilosColores.textoGris,
            size: 19,
          ),
          suffixIcon: IconButton(
            tooltip: 'Limpiar búsqueda',
            icon: const Icon(
              Icons.close,
              color: EstilosColores.textoGris,
              size: 17,
            ),
            onPressed: () {
              busquedaController?.clear();
              onBuscar?.call('');
            },
          ),
          filled: true,
          fillColor: EstilosColores.fondoCampo,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(
              color: EstilosColores.bordes,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(
              color: EstilosColores.primario,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _botonMenu({
    required String titulo,
    required VoidCallback alPresionar,
  }) {
    final bool activo = seccionActiva == titulo;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: InkWell(
        onTap: alPresionar,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: activo
                ? EstilosColores.primario
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            titulo,
            style: EstiloColoresLetras.normal.copyWith(
              fontSize: 12,
              fontWeight:
                  activo ? FontWeight.bold : FontWeight.w500,
              color: activo
                  ? EstilosColores.textoBlanco
                  : EstilosColores.textoGris,
            ),
          ),
        ),
      ),
    );
  }
}
