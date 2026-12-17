
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';

import 'package:entretenimiento_abordo/inicio_button/inicio.dart';
import 'package:entretenimiento_abordo/juegos/juegos.dart';

import 'package:entretenimiento_abordo/musica/musica.dart';
import 'package:entretenimiento_abordo/musica/musica_api.dart';

import 'package:entretenimiento_abordo/peliculas/peliculas_pantalla.dart';

import 'package:entretenimiento_abordo/principal/conjunto/barra_de_arriba.dart';
import 'package:entretenimiento_abordo/barra_de_busqueda/resultados_busqueda.dart';

class PortalPrincipal extends StatefulWidget {
  final int idPasajero;
  final String token;

  const PortalPrincipal({
    super.key,
    required this.idPasajero,
    required this.token,
  });

  @override
  State<PortalPrincipal> createState() => _PortalPrincipalState();
}

class _PortalPrincipalState extends State<PortalPrincipal> {
  final TextEditingController _busquedaController =
      TextEditingController();

  String _seccionActiva = 'Inicio';
  String _textoBusqueda = '';

  // Canción seleccionada desde el buscador.
  Cancion? _cancionPendiente;

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  // CAMBIAR ENTRE SECCIONES
  void _cambiarSeccion(String nuevaSeccion) {
    setState(() {
      _textoBusqueda = '';
      _busquedaController.clear();
      _cancionPendiente = null;
      _seccionActiva = nuevaSeccion;
    });
  }

  // BUSCAR CONTENIDO
  void _buscarContenido(String valor) {
    setState(() {
      _textoBusqueda = valor;
    });
  }

  // SELECCIONAR CANCIÓN DESDE EL BUSCADOR
  void _seleccionarCancionDesdeBusqueda(Cancion cancion) {
    setState(() {
      _cancionPendiente = cancion;

      _textoBusqueda = '';
      _busquedaController.clear();

      _seccionActiva = 'Música';
    });
  }

  // MOSTRAR LA PANTALLA CORRESPONDIENTE
  Widget _obtenerVistaActual() {
    if (_textoBusqueda.trim().isNotEmpty) {
      return ResultadosBusqueda(
        key: const ValueKey('resultados_busqueda'),
        textoBuscado: _textoBusqueda,
        token: widget.token,
        onSeleccionarCancion: _seleccionarCancionDesdeBusqueda,
      );
    }

    switch (_seccionActiva) {
      case 'Películas':
        return const PeliculasPantalla();

      case 'Música':
        return MusicaServicio(
          key: ValueKey(
            'musica_${_cancionPendiente?.idExterno ?? _cancionPendiente?.idMusica ?? "normal"}',
          ),
          token: widget.token,
          cancionInicial: _cancionPendiente,
        );

      case 'Videojuegos':
        return Juegos(
          token: widget.token,
        );

      case 'Inicio':
      default:
        return InicioServicio(
          onIrPeliculas: () => _cambiarSeccion('Películas'),
          onIrMusica: () => _cambiarSeccion('Música'),
          onIrJuegos: () => _cambiarSeccion('Videojuegos'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstilosColores.fondo,
      body: Column(
        children: [
          BarraDeArriba(
            seccionActiva: _seccionActiva,
            busquedaController: _busquedaController,
            onBuscar: _buscarContenido,
            onInicio: () => _cambiarSeccion('Inicio'),
            onPeliculas: () => _cambiarSeccion('Películas'),
            onMusica: () => _cambiarSeccion('Música'),
            onVideojuegos: () => _cambiarSeccion('Videojuegos'),
          ),

          Expanded(
            child: _obtenerVistaActual(),
          ),
        ],
      ),
    );
  }
}
