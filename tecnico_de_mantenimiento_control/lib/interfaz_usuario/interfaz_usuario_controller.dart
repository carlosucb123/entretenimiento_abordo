
class InterfazUsuarioController {
  int opcionSeleccionada = 0;

  final List<String> opciones = [
    'Inicio',
    'Registrar pasajeros',
    'Consultar pasajeros',
    'Editar pasajeros',
    'Catálogo de juegos',
    'Catálogo de música',
    'Catálogo de películas',
    'Editar perfil',
  ];

  void seleccionarOpcion(int indice) {
    opcionSeleccionada = indice;
  }

  String obtenerTitulo() {
    return opciones[opcionSeleccionada];
  }
}
