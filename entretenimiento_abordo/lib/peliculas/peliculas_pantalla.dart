
import 'package:flutter/material.dart';

import 'peliculas.dart';
import 'peliculas_api.dart';
import 'estilo_peliculas.dart';
import 'detalle_pelicula_pantalla.dart';

class PeliculasPantalla extends StatefulWidget {
  const PeliculasPantalla({super.key});

  @override
  State<PeliculasPantalla> createState() =>
      _PeliculasPantallaState();
}

class _PeliculasPantallaState extends State<PeliculasPantalla> {
  late Future<List<Pelicula>> _futuroPeliculas;

  final TextEditingController _buscadorController =
      TextEditingController();

  String _busqueda = '';
  String _categoriaSeleccionada = 'Todas';

  @override
  void initState() {
    super.initState();
    _cargarPeliculas();
  }

  void _cargarPeliculas() {
    setState(() {
      _futuroPeliculas = PeliculasApi.obtenerPeliculas();
    });
  }

  List<String> _obtenerCategorias(List<Pelicula> peliculas) {
    final categorias = peliculas
        .map((pelicula) => pelicula.categoria.trim())
        .where((categoria) => categoria.isNotEmpty)
        .toSet()
        .toList();

    categorias.sort();

    return ['Todas', ...categorias];
  }

  List<Pelicula> _filtrarPeliculas(
    List<Pelicula> peliculas,
  ) {
    return peliculas.where((pelicula) {
      final coincideBusqueda = pelicula.titulo
          .toLowerCase()
          .contains(_busqueda.toLowerCase());

      final coincideCategoria =
          _categoriaSeleccionada == 'Todas' ||
              pelicula.categoria == _categoriaSeleccionada;

      return coincideBusqueda && coincideCategoria;
    }).toList();
  }

  @override
  void dispose() {
    _buscadorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstilosPeliculas.fondo,
      appBar: AppBar(
        backgroundColor: EstilosPeliculas.fondo,
        elevation: 0,
        title: const Text(
          'Películas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _cargarPeliculas,
            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
            tooltip: 'Actualizar catálogo',
          ),
        ],
      ),
      body: FutureBuilder<List<Pelicula>>(
        future: _futuroPeliculas,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: EstilosPeliculas.primario,
              ),
            );
          }

          if (snapshot.hasError) {
            return _mensajeError(snapshot.error.toString());
          }

          final peliculas = snapshot.data ?? [];

          if (peliculas.isEmpty) {
            return _mensajeVacio(
              'No hay películas registradas.',
            );
          }

          final categorias = _obtenerCategorias(peliculas);
          final filtradas = _filtrarPeliculas(peliculas);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  14,
                ),
                child: TextField(
                  controller: _buscadorController,
                  style: const TextStyle(color: Colors.white),
                  decoration: EstilosPeliculas.buscador(),
                  onChanged: (valor) {
                    setState(() {
                      _busqueda = valor;
                    });
                  },
                ),
              ),

              SizedBox(
                height: 45,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: categorias.length,
                  itemBuilder: (context, index) {
                    final categoria = categorias[index];
                    final seleccionada =
                        categoria == _categoriaSeleccionada;

                    return Padding(
                      padding: const EdgeInsets.only(right: 9),
                      child: ChoiceChip(
                        label: Text(categoria),
                        selected: seleccionada,
                        onSelected: (_) {
                          setState(() {
                            _categoriaSeleccionada = categoria;
                          });
                        },
                        selectedColor:
                            EstilosPeliculas.primario,
                        backgroundColor:
                            EstilosPeliculas.tarjeta,
                        labelStyle: TextStyle(
                          color: Colors.white,
                          fontWeight: seleccionada
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  20,
                  18,
                  12,
                ),
                child: Text(
                  'Catálogo (${filtradas.length})',
                  style: EstilosPeliculas.titulo,
                ),
              ),

              Expanded(
                child: filtradas.isEmpty
                    ? _mensajeVacio(
                        'No se encontraron películas.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          24,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisExtent: 310,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: filtradas.length,
                        itemBuilder: (context, index) {
                          return _tarjetaPelicula(
                            filtradas[index],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _tarjetaPelicula(Pelicula pelicula) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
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
      child: Container(
        decoration: BoxDecoration(
          color: EstilosPeliculas.tarjeta,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: pelicula.portadaDisponible &&
                        pelicula.urlPortada.isNotEmpty
                    ? Image.network(
                        pelicula.urlPortada,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _imagenAlternativa(),
                      )
                    : _imagenAlternativa(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                11,
                10,
                11,
                11,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pelicula.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    pelicula.categoria,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EstilosPeliculas.textoSecundario,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(
                        pelicula.tieneVideoDisponible
                            ? Icons.check_circle
                            : Icons.info_outline,
                        size: 15,
                        color: pelicula.tieneVideoDisponible
                            ? EstilosPeliculas.disponible
                            : Colors.orange,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          pelicula.tieneVideoDisponible
                              ? 'Disponible'
                              : 'Contenido pendiente',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                pelicula.tieneVideoDisponible
                                    ? EstilosPeliculas.disponible
                                    : Colors.orange,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagenAlternativa() {
    return Container(
      color: const Color(0xFF292933),
      child: const Center(
        child: Icon(
          Icons.movie,
          size: 55,
          color: Colors.white54,
        ),
      ),
    );
  }

  Widget _mensajeError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              color: Colors.orange,
              size: 55,
            ),
            const SizedBox(height: 15),
            const Text(
              'No se pudo cargar el catálogo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              error,
              style: const TextStyle(
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _cargarPeliculas,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mensajeVacio(String mensaje) {
    return Center(
      child: Text(
        mensaje,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

