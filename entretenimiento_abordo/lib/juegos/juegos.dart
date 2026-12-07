
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/juegos/styles_juegos.dart';
import 'package:entretenimiento_abordo/juegos/juego_web_page.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

// MODELO DE DATOS DE CADA JUEGO
class Juego {
  final String titulo;
  final String categoriaFiltro;
  final String subcategoria;
  final String descripcionCorta;
  final String imagen;
  final String urlJuego;

  const Juego({
    required this.titulo,
    required this.categoriaFiltro,
    required this.subcategoria,
    required this.descripcionCorta,
    required this.imagen,
    required this.urlJuego,
  });
}

// SERVICIO DE JUEGOS
class JuegosServicios extends StatefulWidget {
  const JuegosServicios({super.key});

  @override
  State<JuegosServicios> createState() => _JuegosServiciosState();
}

class _JuegosServiciosState extends State<JuegosServicios> {

  // CATEGORÍA SELECCIONADA
  String _categoriaSeleccionada = 'Todos';

  // CATEGORÍAS DISPONIBLES
  final List<String> _categorias = [
    'Todos',
    'Arcade',
    'Carreras',
    'Puzzle',
    'Casual',
  ];

  // LISTA DE VIDEOJUEGOS
  final List<Juego> _juegos = const [

    Juego(
      titulo: 'Plants vs. Zombies',
      categoriaFiltro: 'Casual',
      subcategoria: 'ESTRATEGIA · DEFENSA',
      descripcionCorta: 'Defiende tu jardín de los zombis.',
      imagen: 'images_entretenimiento_abordo/pvz.jpg',
      urlJuego: 'http://127.0.0.1:8090/juegos/pvz/',
    ),

    Juego(
      titulo: 'Angry Birds',
      categoriaFiltro: 'Arcade',
      subcategoria: 'ARCADE · FÍSICA',
      descripcionCorta: 'Derriba las estructuras.',
      imagen: 'images_entretenimiento_abordo/angry_birds.jpg',
      urlJuego: 'http://127.0.0.1:8090/juegos/angry-birds/AngryBirdsGame.htm',
    ),

    Juego(
      titulo: '2048 Clásico',
      categoriaFiltro: 'Puzzle',
      subcategoria: 'PUZZLE · LÓGICA',
      descripcionCorta: 'Combina números hasta llegar a 2048.',
      imagen: 'images_entretenimiento_abordo/2048.jpg',
      urlJuego: 'http://127.0.0.1:8090/juegos/2048/',
    ),

    Juego(
      titulo: 'Pac-Man',
      categoriaFiltro: 'Casual',
      subcategoria: 'CASUAL · REFLEJOS',
      descripcionCorta: 'Come puntos y escapa de los fantasmas.',
      imagen: 'images_entretenimiento_abordo/pacman.jpg',
      urlJuego: 'http://127.0.0.1:8090/juegos/pacman/',
    ),

    Juego(
      titulo: '5 NOCHES EN LA CAMA DE ALFREDO\'s',
      categoriaFiltro: 'Casual',
      subcategoria: 'TERROR · SUPERVIVENCIA',
      descripcionCorta: 'Sobrevive cinco noches vigilando a los animatrónicos.',
      imagen: 'images_entretenimiento_abordo/fnaf.jpg',
      urlJuego: 'http://127.0.0.1:8090/juegos/fnaf/',
    ),

    Juego(
      titulo: 'Among Us',
      categoriaFiltro: 'Casual',
      subcategoria: 'MULTIJUGADOR · DEDUCCIÓN',
      descripcionCorta: 'Descubre al impostor y juega con tus amigos.',
      imagen: 'images_entretenimiento_abordo/among_us.jpg',
      urlJuego: 'http://127.0.0.1:8090/juegos/among-us/',
    ),
  ];

  // FILTRAR LOS JUEGOS POR CATEGORÍA
  List<Juego> get _juegosFiltrados {
    if (_categoriaSeleccionada == 'Todos') {
      return _juegos;
    }

    return _juegos.where((juego) {
      return juego.categoriaFiltro.toLowerCase() ==
          _categoriaSeleccionada.toLowerCase();
    }).toList();
  }

  // ABRIR EL VIDEOJUEGO SELECCIONADO
  void _abrirJuego(Juego juego) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return JuegoWebPage(
            titulo: juego.titulo,
            urlJuego: juego.urlJuego,
          );
        },
      ),
    );
  }

  // ABRIR FNAF DESDE EL BANNER
  void _abrirFnaf() {
    final juegoFnaf = _juegos[4];
    _abrirJuego(juegoFnaf);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: EstilosColores.fondo,

      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 40,
          vertical: 30,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ENCABEZADO Y FILTROS
            SizedBox(
              width: double.infinity,

              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 20,
                runSpacing: 15,

                children: [

                  // TÍTULO Y DESCRIPCIÓN
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        'Juegos Móviles Instantáneos',
                        style: EstiloColoresLetras.titulo.copyWith(
                          fontSize: 26,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Versiones WebGL ligeras · Juega directo desde el navegador',
                        style: EstiloColoresLetras.descripcion.copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  // BOTONES DE CATEGORÍAS
                  Row(
                    mainAxisSize: MainAxisSize.min,

                    children: _categorias.map((categoria) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 10),

                        child: PildoraFiltroJuego(
                          texto: categoria,
                          seleccionada:
                              _categoriaSeleccionada == categoria,

                          alPresionar: () {
                            setState(() {
                              _categoriaSeleccionada = categoria;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // BANNER DESTACADO: FIVE NIGHTS AT FREDDY'S
            BannerJuegoDestacado(
              insignia: 'TERROR · SUPERVIVENCIA · 165 MB',

              titulo: 'Five Nights at Freddy\'s',

              descripcion:
                  'Sobrevive cinco noches vigilando las cámaras y evitando a los animatrónicos.',

              detallesTecnicos:
                  'Versión Web · Compatible con navegador',

              imagenCircular:
                  'images_entretenimiento_abordo/fnaf.jpg',

              alJugar: _abrirFnaf,
            ),

            const SizedBox(height: 26),

            // CUADRÍCULA DE VIDEOJUEGOS
            LayoutBuilder(
              builder: (context, constraints) {

                // DETERMINAR CANTIDAD DE COLUMNAS
                int columnas = 4;

                if (constraints.maxWidth < 650) {
                  columnas = 1;
                } else if (constraints.maxWidth < 950) {
                  columnas = 2;
                } else if (constraints.maxWidth < 1200) {
                  columnas = 3;
                }

                return GridView.builder(
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: _juegosFiltrados.length,

                  gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columnas,
                    crossAxisSpacing: 22,
                    mainAxisSpacing: 22,
                    childAspectRatio: 0.72,
                  ),

                  itemBuilder: (context, index) {

                    final juego = _juegosFiltrados[index];

                    return TarjetaJuego(
                      titulo: juego.titulo,
                      subcategoria: juego.subcategoria,
                      descripcionCorta: juego.descripcionCorta,
                      imagen: juego.imagen,

                      // ACCIÓN AL PRESIONAR LA TARJETA
                      alPresionar: () {
                        _abrirJuego(juego);
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
