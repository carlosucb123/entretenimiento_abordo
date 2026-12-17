
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/juegos/juegos_api.dart';
import 'package:entretenimiento_abordo/juegos/juego_web_page.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class JuegosServicios extends StatefulWidget {
  final String token;

  const JuegosServicios({
    super.key,
    required this.token,
  });

  @override
  State<JuegosServicios> createState() => _JuegosServiciosState();
}

class _JuegosServiciosState extends State<JuegosServicios> {
  late Future<RespuestaJuegos> _futuroJuegos;

  String _categoriaSeleccionada = 'Todos';

  // Juegos cuyos archivos de ejecución fueron comprobados.
  static const Set<int> _juegosDisponibles = {
    2, // Plants vs. Zombies
    3, // Angry Birds
    4, // 2048
    6, // Five Nights at Freddy's
    7, // Among Us
  };

  @override
  void initState() {
    super.initState();
    _cargarJuegos();
  }

  void _cargarJuegos() {
    _futuroJuegos = JuegosApi.consultarJuegos(
      token: widget.token,
    );
  }

  void _reintentar() {
    setState(() {
      _cargarJuegos();
    });
  }

  // ================================================
  // DISPONIBILIDAD DEL VIDEOJUEGO
  // ================================================

  bool _estaDisponible(Juego juego) {
    return juego.activo &&
        _juegosDisponibles.contains(juego.idJuego) &&
        juego.juegoUrl.isNotEmpty;
  }

  // ================================================
  // CATEGORÍAS
  // ================================================

  List<String> _obtenerCategorias(List<Juego> juegos) {
    final categorias = juegos
        .map((juego) => juego.categoriaFiltro.trim())
        .where((categoria) => categoria.isNotEmpty)
        .toSet()
        .toList();

    categorias.sort();

    return ['Todos', ...categorias];
  }

  List<Juego> _filtrarJuegos(List<Juego> juegos) {
    if (_categoriaSeleccionada == 'Todos') {
      return juegos;
    }

    return juegos.where((juego) {
      return juego.categoriaFiltro == _categoriaSeleccionada;
    }).toList();
  }

  // ================================================
  // ABRIR VIDEOJUEGO
  // ================================================

  void _abrirJuego(Juego juego) {
    if (!_estaDisponible(juego)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Este videojuego estará disponible próximamente.',
          ),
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
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: EstilosColores.fondo,
      child: FutureBuilder<RespuestaJuegos>(
        future: _futuroJuegos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: EstilosColores.primario,
              ),
            );
          }

          if (snapshot.hasError) {
            return _mostrarError(snapshot.error.toString());
          }

          final juegos = snapshot.data?.juegos ?? [];

          if (juegos.isEmpty) {
            return _mostrarVacio();
          }

          final disponibles = juegos.where(_estaDisponible).length;

          final categorias = _obtenerCategorias(juegos);
          final juegosFiltrados = _filtrarJuegos(juegos);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Videojuegos',
                      style: TextStyle(
                        color: EstilosColores.textoBlanco,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${juegos.length} juegos en el catálogo · '
                      '$disponibles disponibles',
                      style: const TextStyle(
                        color: EstilosColores.textoGris,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categorias.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final categoria = categorias[index];

                          final seleccionada =
                              _categoriaSeleccionada == categoria;

                          return ChoiceChip(
                            label: Text(categoria),
                            selected: seleccionada,
                            onSelected: (_) {
                              setState(() {
                                _categoriaSeleccionada = categoria;
                              });
                            },
                            selectedColor: EstilosColores.primario,
                            backgroundColor:
                                EstilosColores.fondoSecundario,
                            labelStyle: TextStyle(
                              color: seleccionada
                                  ? Colors.white
                                  : EstilosColores.textoGris,
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide(
                              color: seleccionada
                                  ? EstilosColores.primario
                                  : EstilosColores.bordes,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: juegosFiltrados.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay juegos en esta categoría.',
                          style: TextStyle(
                            color: EstilosColores.textoGris,
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final ancho = constraints.maxWidth;

                          final columnas = ancho >= 1100
                              ? 5
                              : ancho >= 800
                                  ? 4
                                  : ancho >= 550
                                      ? 3
                                      : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              28,
                              12,
                              28,
                              28,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columnas,
                              crossAxisSpacing: 18,
                              mainAxisSpacing: 18,
                              childAspectRatio: 0.78,
                            ),
                            itemCount: juegosFiltrados.length,
                            itemBuilder: (context, index) {
                              return _tarjetaJuego(
                                juegosFiltrados[index],
                              );
                            },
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

  // ================================================
  // TARJETA DEL VIDEOJUEGO
  // ================================================

  Widget _tarjetaJuego(Juego juego) {
    final disponible = _estaDisponible(juego);

    return InkWell(
      onTap: () => _abrirJuego(juego),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: EstilosColores.fondoSecundario,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: EstilosColores.bordes,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // PORTADA PROCEDENTE DE POSTGRESQL
                  _construirPortada(juego),

                  // ETIQUETA DE DISPONIBILIDAD
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: disponible
                            ? EstilosColores.primario
                            : EstilosColores.fondoCampo,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        disponible ? 'JUGAR' : 'PRÓXIMAMENTE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    juego.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EstilosColores.textoBlanco,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    disponible
                        ? (juego.subcategoria.isNotEmpty
                            ? juego.subcategoria
                            : juego.categoriaFiltro)
                        : 'Próximamente',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EstilosColores.textoGris,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================
  // CARGAR PORTADA
  // ================================================

  Widget _construirPortada(Juego juego) {
    final url = juego.imagenUrl;

    if (url.isEmpty) {
      debugPrint(
        'JUEGOS: ${juego.titulo} (ID ${juego.idJuego}) no tiene portada.',
      );

      return _imagenAlternativa();
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.medium,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return Container(
          color: EstilosColores.fondoCampo,
          child: const Center(
            child: CircularProgressIndicator(
              color: EstilosColores.primario,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint(
          'JUEGOS: ERROR AL CARGAR PORTADA\n'
          'Juego: ${juego.titulo}\n'
          'ID: ${juego.idJuego}\n'
          'URL: $url\n'
          'Error: $error',
        );

        return _imagenAlternativa();
      },
    );
  }

  // ================================================
  // IMAGEN ALTERNATIVA
  // ================================================

  Widget _imagenAlternativa() {
    return Container(
      color: EstilosColores.fondoCampo,
      child: const Center(
        child: Icon(
          Icons.sports_esports,
          color: EstilosColores.primario,
          size: 55,
        ),
      ),
    );
  }

  // ================================================
  // ERROR DE CATÁLOGO
  // ================================================

  Widget _mostrarError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              color: EstilosColores.error,
              size: 55,
            ),
            const SizedBox(height: 15),
            const Text(
              'No se pudo cargar el catálogo',
              style: TextStyle(
                color: EstilosColores.textoBlanco,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: EstilosColores.textoGris,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _reintentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: EstilosColores.primario,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================
  // CATÁLOGO VACÍO
  // ================================================

  Widget _mostrarVacio() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sports_esports_outlined,
            color: EstilosColores.primario,
            size: 65,
          ),
          SizedBox(height: 15),
          Text(
            'No hay videojuegos en el catálogo',
            style: TextStyle(
              color: EstilosColores.textoBlanco,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
