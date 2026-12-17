import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class SearchServicios extends StatelessWidget {
  final String textoBuscado;

  const SearchServicios({
    super.key,
    required this.textoBuscado,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: EstilosColores.fondo,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            textoBuscado.isEmpty
                ? 'Explorar catálogo completo'
                : 'Resultados para: "$textoBuscado"',
            style: EstiloColoresLetras.titulo.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 20),
          // Aquí irán las tarjetas filtradas cuando conectes tus datos
          Expanded(
            child: Center(
              child: Text(
                textoBuscado.isEmpty
                    ? 'Escribe en el buscador superior para encontrar películas, música o juegos.'
                    : 'Buscando coincidencias para "$textoBuscado"...',
                style: EstiloColoresLetras.descripcion,
              ),
            ),
          ),
        ],
      ),
    );
  }
}