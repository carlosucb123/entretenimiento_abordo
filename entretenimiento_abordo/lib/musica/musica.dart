
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

import 'musica_api.dart';
import 'reproductor_musica.dart';
import 'estilos_musica.dart';

class MusicaServicio extends StatefulWidget {
  final String token;
  final Cancion? cancionInicial;

  const MusicaServicio({
    super.key,
    required this.token,
    this.cancionInicial,
  });

  @override
  State<MusicaServicio> createState() => _MusicaServicioState();
}

class _MusicaServicioState extends State<MusicaServicio>
    with SingleTickerProviderStateMixin {
  late final AnimationController _discoController;
  late final MusicaApi _musicaApi;
  late final ReproductorMusica _reproductor;

  List<Cancion> _canciones = [];

  bool _cargandoCatalogo = true;
  bool _cancionInicialProcesada = false;

  String? _errorCatalogo;

  int _indicePlaylist = 0;
  int _indiceCancion = 0;

  List<MapEntry<String, List<Cancion>>> get _playlists {
    final Map<String, List<Cancion>> grupos = {};

    for (final cancion in _canciones) {
      final nombre = cancion.nombrePlaylist;
      grupos.putIfAbsent(nombre, () => []);
      grupos[nombre]!.add(cancion);
    }

    return grupos.entries.toList();
  }

  List<Cancion> get _cancionesPlaylist {
    final listas = _playlists;

    if (listas.isEmpty || _indicePlaylist >= listas.length) {
      return [];
    }

    return listas[_indicePlaylist].value;
  }

  Cancion? get _cancionSeleccionada {
    final canciones = _cancionesPlaylist;

    if (canciones.isEmpty || _indiceCancion >= canciones.length) {
      return null;
    }

    return canciones[_indiceCancion];
  }

  Cancion? get _cancionActual =>
      _reproductor.cancionActual ?? _cancionSeleccionada;

  @override
  void initState() {
    super.initState();

    _discoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _musicaApi = MusicaApi(token: widget.token);

    _reproductor = ReproductorMusica(
      token: widget.token,
    );

    _reproductor.addListener(_actualizarReproductor);

    _cargarMusicas();
  }

  void _actualizarReproductor() {
    if (!mounted) return;

    if (_reproductor.reproduciendo) {
      if (!_discoController.isAnimating) {
        _discoController.repeat();
      }
    } else {
      _discoController.stop();
    }

    setState(() {});
  }

  Future<void> _cargarMusicas() async {
    setState(() {
      _cargandoCatalogo = true;
      _errorCatalogo = null;
    });

    try {
      final canciones = await _musicaApi.obtenerMusicas();

      if (!mounted) return;

      setState(() {
        _canciones = canciones;
        _indicePlaylist = 0;
        _indiceCancion = 0;
        _cargandoCatalogo = false;
      });

      await _seleccionarCancionInicial();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorCatalogo = e.toString().replaceFirst('Exception: ', '');
        _cargandoCatalogo = false;
      });
    }
  }

  Future<void> _seleccionarCancionInicial() async {
    final cancionBuscada = widget.cancionInicial;

    if (cancionBuscada == null || _cancionInicialProcesada) {
      return;
    }

    _cancionInicialProcesada = true;

    final indice = _canciones.indexWhere((cancion) {
      return cancion.idExterno.toString() ==
              cancionBuscada.idExterno.toString() ||
          cancion.idMusica.toString() ==
              cancionBuscada.idMusica.toString();
    });

    if (indice < 0) {
      return;
    }

    final cancionEncontrada = _canciones[indice];

    final indicePlaylist = _playlists.indexWhere(
      (playlist) => playlist.value.any(
        (cancion) =>
            cancion.idExterno.toString() ==
            cancionEncontrada.idExterno.toString(),
      ),
    );

    if (indicePlaylist < 0 || !mounted) {
      return;
    }

    final cancionesPlaylist = _playlists[indicePlaylist].value;

    final indiceCancion = cancionesPlaylist.indexWhere(
      (cancion) =>
          cancion.idExterno.toString() ==
          cancionEncontrada.idExterno.toString(),
    );

    if (indiceCancion < 0) {
      return;
    }

    setState(() {
      _indicePlaylist = indicePlaylist;
      _indiceCancion = indiceCancion;
    });

    await _seleccionarCancion(indiceCancion);
  }

  Future<void> _seleccionarCancion(int index) async {
    if (index < 0 || index >= _cancionesPlaylist.length) return;

    final cancion = _cancionesPlaylist[index];

    setState(() {
      _indiceCancion = index;
    });

    if (!cancion.mp3Disponible) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Esta canción todavía no tiene un MP3 disponible.',
          ),
        ),
      );
      return;
    }

    await _reproductor.reproducir(cancion);
  }

  Future<void> _cambiarPlaylist(int index) async {
    if (index < 0 || index >= _playlists.length) return;

    await _reproductor.detener();

    if (!mounted) return;

    setState(() {
      _indicePlaylist = index;
      _indiceCancion = 0;
    });
  }

  Future<void> _reproducirSiguiente() async {
    final canciones = _cancionesPlaylist;

    if (canciones.isEmpty) return;

    for (int i = _indiceCancion + 1; i < canciones.length; i++) {
      if (canciones[i].mp3Disponible) {
        await _seleccionarCancion(i);
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No hay más canciones disponibles en esta lista.'),
      ),
    );
  }

  Future<void> _reproducirAnterior() async {
    final canciones = _cancionesPlaylist;

    if (canciones.isEmpty) return;

    for (int i = _indiceCancion - 1; i >= 0; i--) {
      if (canciones[i].mp3Disponible) {
        await _seleccionarCancion(i);
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No hay canciones anteriores disponibles.'),
      ),
    );
  }

  @override
  void dispose() {
    _discoController.dispose();
    _reproductor.removeListener(_actualizarReproductor);
    _reproductor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cargandoCatalogo) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorCatalogo != null) {
      return _construirEstadoError();
    }

    if (_canciones.isEmpty) {
      return _construirEstadoVacio();
    }

    final cancionActual = _cancionActual;
    final playlistActual = _playlists[_indicePlaylist];

    return AnimatedBuilder(
      animation: _reproductor,
      builder: (context, child) {
        final reproduciendo = _reproductor.reproduciendo;
        final cargando = _reproductor.cargando;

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
                Text(
                  'Música sin límites',
                  style: EstiloColoresLetras.titulo.copyWith(
                    fontSize: 26,
                  ),
                ),
                const SizedBox(height: 26),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final contenidoIzquierdo = _construirPanelIzquierdo(
                      cancionActual,
                      reproduciendo,
                      cargando,
                    );

                    final contenidoDerecho = _construirPanelCanciones(
                      playlistActual,
                      reproduciendo,
                    );

                    if (constraints.maxWidth < 850) {
                      return Column(
                        children: [
                          contenidoIzquierdo,
                          const SizedBox(height: 24),
                          contenidoDerecho,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 310,
                          child: contenidoIzquierdo,
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: contenidoDerecho,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _construirPanelIzquierdo(
    Cancion? cancion,
    bool reproduciendo,
    bool cargando,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: EstilosMusica.panelTarjeta,
      child: Column(
        children: [
          Text(
            cancion?.titulo ?? 'Selecciona una canción',
            textAlign: TextAlign.center,
            style: EstiloColoresLetras.subtitulo.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          DiscoGiratorio(
            animacionGiro: _discoController,
            imagenDisco: cancion?.urlPortada ?? '',
            reproduciendo: reproduciendo,
          ),
          const SizedBox(height: 18),
          Text(
            cancion?.artista ?? 'Artista desconocido',
            textAlign: TextAlign.center,
            style: EstilosMusica.artistaDestacado,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 24,
            child: EcualizadorSimulado(
              activo: reproduciendo,
            ),
          ),
          const SizedBox(height: 16),
          if (cargando)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            )
          else
            _construirControles(cancion),
          const SizedBox(height: 12),
          if (_reproductor.error != null)
            Text(
              _reproductor.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          const SizedBox(height: 12),
          Divider(
            color: EstilosColores.bordes.withOpacity(0.6),
            height: 1,
          ),
          const SizedBox(height: 18),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          lista.key,
                          overflow: TextOverflow.ellipsis,
                          style: EstiloColoresLetras.normal.copyWith(
                            fontSize: 13,
                            fontWeight: activa
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: activa
                                ? EstilosColores.textoBlanco
                                : EstilosColores.textoGris,
                          ),
                        ),
                      ),
                      Text(
                        '${lista.value.length}',
                        style: EstiloColoresLetras.normal.copyWith(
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
    );
  }

  Widget _construirControles(Cancion? cancion) {
    final duracion = _reproductor.duracion;
    final posicion = _reproductor.posicion;

    final maximo = duracion.inMilliseconds > 0
        ? duracion.inMilliseconds.toDouble()
        : 1.0;

    final valor = posicion.inMilliseconds
        .toDouble()
        .clamp(0.0, maximo);

    return Column(
      children: [
        Row(
          children: [
            Text(
              _reproductor.formatearDuracion(posicion),
              style: EstiloColoresLetras.descripcion.copyWith(
                fontSize: 11,
              ),
            ),
            Expanded(
              child: Slider(
                min: 0,
                max: maximo,
                value: valor,
                activeColor: EstilosColores.primario,
                inactiveColor: EstilosColores.bordes,
                onChanged: duracion == Duration.zero
                    ? null
                    : (nuevoValor) {
                        _reproductor.cambiarPosicion(
                          nuevoValor / 1000,
                        );
                      },
              ),
            ),
            Text(
              _reproductor.formatearDuracion(duracion),
              style: EstiloColoresLetras.descripcion.copyWith(
                fontSize: 11,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Canción anterior',
              onPressed: _reproducirAnterior,
              icon: const Icon(Icons.skip_previous_rounded),
              color: EstilosColores.textoBlanco,
              iconSize: 30,
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: EstilosColores.primario,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                tooltip: _reproductor.reproduciendo
                    ? 'Pausar'
                    : 'Reproducir',
                onPressed: cancion == null
                    ? null
                    : () {
                        if (_reproductor.cancionActual == null &&
                            cancion.mp3Disponible) {
                          _reproductor.reproducir(cancion);
                        } else {
                          _reproductor.alternarReproduccion();
                        }
                      },
                icon: Icon(
                  _reproductor.reproduciendo
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
                color: Colors.white,
                iconSize: 30,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              tooltip: 'Siguiente canción',
              onPressed: _reproducirSiguiente,
              icon: const Icon(Icons.skip_next_rounded),
              color: EstilosColores.textoBlanco,
              iconSize: 30,
            ),
          ],
        ),
      ],
    );
  }

  Widget _construirPanelCanciones(
    MapEntry<String, List<Cancion>> playlist,
    bool reproduciendo,
  ) {
    final canciones = playlist.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: EstilosMusica.panelTarjeta,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.key,
                      style: EstiloColoresLetras.titulo.copyWith(
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Selecciona una canción para reproducirla',
                      style: EstiloColoresLetras.descripcion,
                    ),
                  ],
                ),
              ),
              BotonReproducirLista(
                reproduciendo: reproduciendo,
                alPresionar: () {
                  if (_reproductor.cancionActual == null) {
                    final indice = canciones.indexWhere(
                      (c) => c.mp3Disponible,
                    );

                    if (indice >= 0) {
                      _seleccionarCancion(indice);
                    }
                  } else {
                    _reproductor.alternarReproduccion();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 26),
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
                  width: 65,
                  child: Text(
                    'ESTADO',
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
          ...List.generate(canciones.length, (index) {
            final cancion = canciones[index];

            final sonando =
                _reproductor.cancionActual?.idExterno ==
                cancion.idExterno;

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
                          style: EstiloColoresLetras.normal.copyWith(
                            fontWeight: FontWeight.bold,
                            color: sonando
                                ? EstilosColores.primario
                                : EstilosColores.textoGris,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cancion.titulo,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: EstiloColoresLetras.normal.copyWith(
                                fontWeight: sonando
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: EstilosColores.textoBlanco,
                              ),
                            ),
                            if (cancion.esMock)
                              const Text(
                                'Contenido de demostración',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.orangeAccent,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          cancion.artista,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: EstiloColoresLetras.descripcion,
                        ),
                      ),
                      SizedBox(
                        width: 65,
                        child: Text(
                          cancion.mp3Disponible ? 'Disponible' : 'Sin audio',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 10,
                            color: cancion.mp3Disponible
                                ? Colors.greenAccent
                                : EstilosColores.textoGris,
                          ),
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
    );
  }

  Widget _construirEstadoError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Colors.redAccent,
              size: 55,
            ),
            const SizedBox(height: 16),
            Text(
              'No se pudo cargar la música',
              style: EstiloColoresLetras.titulo,
            ),
            const SizedBox(height: 8),
            Text(
              _errorCatalogo ?? 'Error desconocido',
              textAlign: TextAlign.center,
              style: EstiloColoresLetras.descripcion,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _cargarMusicas,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirEstadoVacio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.library_music_outlined,
            size: 55,
            color: EstilosColores.primario,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay canciones disponibles',
            style: EstiloColoresLetras.titulo,
          ),
          const SizedBox(height: 8),
          Text(
            'El catálogo no contiene canciones activas.',
            style: EstiloColoresLetras.descripcion,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _cargarMusicas,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }
}
