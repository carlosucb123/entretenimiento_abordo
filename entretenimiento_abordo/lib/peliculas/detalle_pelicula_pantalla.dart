
import 'package:flutter/material.dart';

import 'peliculas.dart';
import 'estilo_peliculas.dart';
import 'reproductor_pelicula.dart';

class DetallePeliculaPantalla extends StatelessWidget {
  final Pelicula pelicula;

  const DetallePeliculaPantalla({
    super.key,
    required this.pelicula,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstilosPeliculas.fondo,
      appBar: AppBar(
        backgroundColor: EstilosPeliculas.fondo,
        foregroundColor: Colors.white,
        title: const Text('Detalles'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: pelicula.urlPortada.isNotEmpty
                    ? Image.network(
                        pelicula.urlPortada,
                        width: 260,
                        height: 360,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagenAlternativa();
                        },
                      )
                    : _imagenAlternativa(),
              ),
            ),

            const SizedBox(height: 25),

            Text(
              pelicula.titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: EstilosPeliculas.primario,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                pelicula.categoria,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Sinopsis',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              pelicula.descripcion,
              style: const TextStyle(
                color: EstilosPeliculas.textoSecundario,
                fontSize: 16,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 30),

            if (pelicula.tieneVideoDisponible)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReproductorPelicula(
                          titulo: pelicula.titulo,
                          urlVideo: pelicula.urlCompletaVideo,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'REPRODUCIR PELÍCULA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: EstilosPeliculas.primario,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _imagenAlternativa() {
    return Container(
      width: 260,
      height: 360,
      color: EstilosPeliculas.tarjeta,
      child: const Icon(
        Icons.movie,
        size: 90,
        color: EstilosPeliculas.textoSecundario,
      ),
    );
  }
}
