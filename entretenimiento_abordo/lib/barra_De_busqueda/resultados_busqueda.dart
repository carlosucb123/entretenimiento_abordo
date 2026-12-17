
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/barra_de_busqueda/barra_busqueda.dart';

import 'package:entretenimiento_abordo/peliculas/peliculas.dart';
import 'package:entretenimiento_abordo/peliculas/peliculas_api.dart';
import 'package:entretenimiento_abordo/peliculas/detalle_pelicula_pantalla.dart';

import 'package:entretenimiento_abordo/juegos/juegos_api.dart';
import 'package:entretenimiento_abordo/juegos/juego_web_page.dart';

import 'package:entretenimiento_abordo/musica/musica_api.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';

class ResultadosBusqueda extends StatefulWidget {
  final String textoBuscado;
  final String token;

  // Envía la canción seleccionada a PortalPrincipal.
  final ValueChanged<Cancion> onSeleccionarCancion;

  const ResultadosBusqueda({
    super.key,
    required this.textoBuscado,
    required this.token,
    required this.onSeleccionarCancion,
  });

  @override
  State<ResultadosBusqueda> createState() => _ResultadosBusquedaState();
}

class _ResultadosBusquedaState extends State<ResultadosBusqueda> {
  List<Pelicula> peliculas = [];
  List<Cancion> canciones = [];
  List<Juego> juegos = [];

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _buscarContenido();
  }

  @override
  void didUpdateWidget(covariant ResultadosBusqueda oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.textoBuscado != widget.textoBuscado ||
        oldWidget.token != widget.token) {
      _buscarContenido();
    }
  }

  Future<void> _buscarContenido() async {
    final consulta = widget.textoBuscado.trim();

    if (consulta.isEmpty) {
      setState(() {
        peliculas = [];
        canciones = [];
        juegos = [];
        cargando = false;
        error = null;
      });
      return;
    }

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final resultados = await Future.wait([
        PeliculasApi.obtenerPeliculas(),
        MusicaApi(token: widget.token).obtenerMusicas(),
        JuegosApi.consultarJuegos(token: widget.token),
      ]);

      if (!mounted) return;

      final listaPeliculas = resultados[0] as List<Pelicula>;
      final listaCanciones = resultados[1] as List<Cancion>;
      final respuestaJuegos = resultados[2] as RespuestaJuegos;

      setState(() {
        peliculas = listaPeliculas.where((pelicula) {
          return BarraBusqueda.coincide(consulta, [
            pelicula.titulo,
            pelicula.categoria,
            pelicula.descripcion,
          ]);
        }).toList();

        canciones = listaCanciones.where((cancion) {
          return BarraBusqueda.coincide(consulta, [
            cancion.titulo,
            cancion.artista,
            cancion.album,
          ]);
        }).toList();

        juegos = respuestaJuegos.juegos.where((juego) {
          return BarraBusqueda.coincide(consulta, [
            juego.titulo,
            juego.categoriaFiltro,
            juego.subcategoria,
            juego.descripcionCorta,
          ]);
        }).toList();

        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudieron cargar los resultados. $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = peliculas.length + canciones.length + juegos.length;

    return Container(
      color: EstilosColores.fondo,
      child: cargando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : total == 0
                  ? const Center(
                      child: Text(
                        'No se encontraron resultados.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Resultados para "${widget.textoBuscado}"',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$total resultados encontrados',
                          style: const TextStyle(color: Colors.white60),
                        ),
                        const SizedBox(height: 20),

                        if (peliculas.isNotEmpty) ...[
                          _tituloSeccion('PELÍCULAS'),
                          ...peliculas.map(_tarjetaPelicula),
                        ],

                        if (canciones.isNotEmpty) ...[
                          _tituloSeccion('MÚSICA'),
                          ...canciones.map(_tarjetaCancion),
                        ],

                        if (juegos.isNotEmpty) ...[
                          _tituloSeccion('VIDEOJUEGOS'),
                          ...juegos.map(_tarjetaJuego),
                        ],
                      ],
                    ),
    );
  }

  Widget _tituloSeccion(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(top: 15, bottom: 10),
      child: Text(
        titulo,
        style: const TextStyle(
          color: Color(0xFF7C3AED),
          fontSize: 15,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _tarjetaPelicula(Pelicula pelicula) {
    return _tarjeta(
      titulo: pelicula.titulo,
      subtitulo: pelicula.categoria,
      icono: Icons.movie_outlined,
      imagen: pelicula.urlPortada,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetallePeliculaPantalla(
              pelicula: pelicula,
            ),
          ),
        );
      },
    );
  }

  Widget _tarjetaCancion(Cancion cancion) {
    return _tarjeta(
      titulo: cancion.titulo,
      subtitulo: cancion.artista,
      icono: Icons.music_note,
      imagen: cancion.urlPortada,
      onTap: () {
        widget.onSeleccionarCancion(cancion);
      },
    );
  }

  Widget _tarjetaJuego(Juego juego) {
    return _tarjeta(
      titulo: juego.titulo,
      subtitulo: juego.categoriaFiltro,
      icono: Icons.sports_esports_outlined,
      imagen: juego.imagenUrl,
      onTap: () {
        if (!juego.activo || !juego.tieneUrlJuego) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Este videojuego no está disponible.'),
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JuegoWebPage(
              titulo: juego.titulo,
              url: juego.juegoUrl,
            ),
          ),
        );
      },
    );
  }

  Widget _tarjeta({
    required String titulo,
    required String subtitulo,
    required IconData icono,
    required String imagen,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF0E111D),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: imagen.isNotEmpty
              ? Image.network(
                  imagen,
                  width: 52,
                  height: 58,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _iconoAlternativo(icono),
                )
              : _iconoAlternativo(icono),
        ),
        title: Text(
          titulo,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitulo,
          style: const TextStyle(color: Colors.white60),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white54,
          size: 16,
        ),
      ),
    );
  }

  Widget _iconoAlternativo(IconData icono) {
    return Container(
      width: 52,
      height: 58,
      color: const Color(0xFF171B2A),
      child: Icon(
        icono,
        color: const Color(0xFF7C3AED),
      ),
    );
  }
}
