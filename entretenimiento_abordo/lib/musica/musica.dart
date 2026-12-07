import 'package:entretenimiento_abordo/musica/estilos_musica.dart';
import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class Cancion {
  final String titulo;
  final String artista;
  final String duracion;
  final String portada;

  const Cancion({
    required this.titulo,
    required this.artista,
    required this.duracion,
    required this.portada,
  });
}

class ListaReproduccion {
  final String nombre;
  final List<Cancion> canciones;

  const ListaReproduccion({
    required this.nombre,
    required this.canciones,
  });
}

class MusicaServicio extends StatefulWidget {
  const MusicaServicio({super.key});

  @override
  State<MusicaServicio> createState() => _MusicaServicioState();
}

class _MusicaServicioState extends State<MusicaServicio>
    with SingleTickerProviderStateMixin {
  late final AnimationController _discoController;
  bool _reproduciendo = true;
  int _indicePlaylist = 0;
  int _indiceCancion = 0;

  // DATOS SIMULADOS DE LISTAS Y CANCIONES
  final List<ListaReproduccion> _playlists = const [
    ListaReproduccion(
      nombre: 'Top 50 a Bordo',
      canciones: [
        Cancion(
          titulo: 'Midnight Express',
          artista: 'E3 Synth Collective',
          duracion: '3:42',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Neon Highway',
          artista: 'Velvet Drive',
          duracion: '4:05',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Altitude 4000',
          artista: 'Andes Electronic',
          duracion: '3:18',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Starlight Bus',
          artista: 'Nocturne FM',
          duracion: '3:54',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
      ],
    ),
    ListaReproduccion(
      nombre: 'Rock Clásico',
      canciones: [
        Cancion(
          titulo: 'Smells Like Teen Spirit',
          artista: 'Nirvana',
          duracion: '5:01',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Come As You Are',
          artista: 'Nirvana',
          duracion: '3:39',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Lithium',
          artista: 'Nirvana',
          duracion: '4:17',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
      ],
    ),
    ListaReproduccion(
      nombre: 'Electrónica',
      canciones: [
        Cancion(
          titulo: 'Altiplano Beats',
          artista: 'Illimani Sound',
          duracion: '3:29',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Night Route',
          artista: 'Solaris',
          duracion: '4:12',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
        Cancion(
          titulo: 'Horizon Pulse',
          artista: 'Killa Wave',
          duracion: '3:50',
          portada: 'images_entretenimiento_abordo/disco_nirvana.png',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _discoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(); // Empieza girando automáticamente
  }

  @override
  void dispose() {
    _discoController.dispose();
    super.dispose();
  }

  void _alternarReproduccion() {
    setState(() {
      _reproduciendo = !_reproduciendo;
      if (_reproduciendo) {
        _discoController.repeat();
      } else {
        _discoController.stop();
      }
    });
  }

  void _seleccionarCancion(int index) {
    setState(() {
      _indiceCancion = index;
      _reproduciendo = true;
      _discoController.repeat();
    });
  }

  void _cambiarPlaylist(int index) {
    setState(() {
      _indicePlaylist = index;
      _indiceCancion = 0;
      _reproduciendo = true;
      _discoController.repeat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final playlistActual = _playlists[_indicePlaylist];
    final cancionActual = playlistActual.canciones[_indiceCancion];

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: EstilosColores.fondo,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Música sin límites',
              style: EstiloColoresLetras.titulo.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 26),

            // DISEÑO DE DOS COLUMNAS (IZQUIERDA: DISCO Y LISTAS | DERECHA: CANCIONES)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PANEL IZQUIERDO
                SizedBox(
                  width: 310,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: EstilosMusica.panelTarjeta,
                    child: Column(
                      children: [
                        Text(
                          cancionActual.titulo,
                          textAlign: TextAlign.center,
                          style: EstiloColoresLetras.subtitulo.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // DISCO GIRATORIO
                        DiscoGiratorio(
                          animacionGiro: _discoController,
                          imagenDisco: cancionActual.portada,
                          reproduciendo: _reproduciendo,
                        ),
                        const SizedBox(height: 18),

                        Text(
                          cancionActual.artista,
                          style: EstilosMusica.artistaDestacado,
                        ),
                        const SizedBox(height: 16),

                        // ECUALIZADOR SIMULADO
                        SizedBox(
                          height: 24,
                          child: EcualizadorSimulado(activo: _reproduciendo),
                        ),
                        const SizedBox(height: 16),
                        Divider(
                          color: EstilosColores.bordes.withOpacity(0.6),
                          height: 1,
                        ),
                        const SizedBox(height: 18),

                        // LISTAS DESTACADAS
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'LISTAS DESTACADAS',
                            style: EstilosMusica.encabezadoTabla,
                          ),
                        ),
                        const SizedBox(height: 12),

                        ...List.generate(_playlists.length, (index) {
                          final lista = _playlists[index];
                          final activa = index == _indicePlaylist;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              onTap: () => _cambiarPlaylist(index),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: EstilosMusica.itemPlaylist(activa),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      lista.nombre,
                                      style: EstiloColoresLetras.normal
                                          .copyWith(
                                        fontSize: 13,
                                        fontWeight: activa
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: activa
                                            ? EstilosColores.textoBlanco
                                            : EstilosColores.textoGris,
                                      ),
                                    ),
                                    Text(
                                      '${lista.canciones.length}',
                                      style: EstiloColoresLetras.normal
                                          .copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: activa
                                            ? EstilosColores.primario
                                            : EstilosColores.textoGris,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 28),

                // PANEL DERECHO: LISTA DE CANCIONES
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: EstilosMusica.panelTarjeta,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // CABECERA DE LA PLAYLIST
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  playlistActual.nombre,
                                  style: EstiloColoresLetras.titulo.copyWith(
                                    fontSize: 22,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Haz clic en cualquier canción para reproducirla',
                                  style: EstiloColoresLetras.descripcion,
                                ),
                              ],
                            ),
                            BotonReproducirLista(
                              reproduciendo: _reproduciendo,
                              alPresionar: _alternarReproduccion,
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),

                        // ENCABEZADOS DE COLUMNAS
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 36,
                                child: Text(
                                  '#',
                                  style: EstilosMusica.encabezadoTabla,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'TÍTULO',
                                  style: EstilosMusica.encabezadoTabla,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'ARTISTA',
                                  style: EstilosMusica.encabezadoTabla,
                                ),
                              ),
                              SizedBox(
                                width: 55,
                                child: Text(
                                  'DUR.',
                                  textAlign: TextAlign.right,
                                  style: EstilosMusica.encabezadoTabla,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          color: EstilosColores.bordes.withOpacity(0.6),
                          height: 16,
                        ),

                        // FILAS DE CANCIONES
                        ...List.generate(playlistActual.canciones.length, (
                          index,
                        ) {
                          final cancion = playlistActual.canciones[index];
                          final sonando = index == _indiceCancion;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: InkWell(
                              onTap: () => _seleccionarCancion(index),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: EstilosMusica.filaCancion(sonando),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 36,
                                      child: Text(
                                        '${index + 1}',
                                        style: EstiloColoresLetras.normal
                                            .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: sonando
                                              ? EstilosColores.primario
                                              : EstilosColores.textoGris,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        cancion.titulo,
                                        style: EstiloColoresLetras.normal
                                            .copyWith(
                                          fontWeight: sonando
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: EstilosColores.textoBlanco,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        cancion.artista,
                                        style: EstiloColoresLetras.descripcion,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 55,
                                      child: Text(
                                        cancion.duracion,
                                        textAlign: TextAlign.right,
                                        style: EstiloColoresLetras.descripcion,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}