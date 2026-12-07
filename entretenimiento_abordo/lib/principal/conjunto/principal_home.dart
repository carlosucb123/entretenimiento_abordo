
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';
import 'package:entretenimiento_abordo/inicio_button/inicio.dart';
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';

import 'package:entretenimiento_abordo/juegos/juegos.dart';
import 'package:entretenimiento_abordo/musica/musica.dart';
import 'package:entretenimiento_abordo/peliculas/peliculas_pantalla.dart';

import 'package:entretenimiento_abordo/principal/conjunto/barra_de_arriba.dart';
import 'package:entretenimiento_abordo/principal/conjunto/search.dart';

class PortalPrincipal extends StatefulWidget {
  final int idPasajero;

  const PortalPrincipal({
    super.key,
    required this.idPasajero,
  });

  @override
  State<PortalPrincipal> createState() => _PortalPrincipalState();
}

class _PortalPrincipalState extends State<PortalPrincipal> {
  final TextEditingController _busquedaController =
      TextEditingController();

  String _seccionActiva = 'Inicio';
  String _textoBusqueda = '';

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  void _cambiarSeccion(String nuevaSeccion) {
    setState(() {
      _textoBusqueda = '';
      _busquedaController.clear();
      _seccionActiva = nuevaSeccion;
    });
  }

  Widget _obtenerVistaActual() {
    if (_textoBusqueda.trim().isNotEmpty) {
      return SearchServicios(
        textoBuscado: _textoBusqueda,
      );
    }

    switch (_seccionActiva) {
      case 'Películas':
        return const PeliculasPantalla();

      case 'Música':
        return const MusicaServicio();

      case 'Videojuegos':
        return const JuegosServicios();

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
            onBuscar: (valor) {
              setState(() {
                _textoBusqueda = valor;
              });
            },
            onInicio: () => _cambiarSeccion('Inicio'),
            onPeliculas: () => _cambiarSeccion('Películas'),
            onMusica: () => _cambiarSeccion('Música'),
            onVideojuegos: () => _cambiarSeccion('Videojuegos'),
            onSalir: () {
              Navigator.pop(context);
            },
          ),
          Expanded(
            child: _obtenerVistaActual(),
          ),
        ],
      ),
    );
  }
}
