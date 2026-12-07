import 'package:flutter/material.dart';

import 'inicio_controller.dart';
import 'inicio_styles.dart';

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  late final InicioController controller;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    controller = InicioController();
    controller.comprobarApi();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    controller.dispose();
    super.dispose();
  }

  final metodos = [
    {
      'metodo': 'GET',
      'color': InicioStyles.verde,
      'titulo': 'Consultar información',
      'descripcion':
          'Obtiene información del servidor sin modificar los registros.',
      'ejemplo': 'GET /pasajeros',
    },
    {
      'metodo': 'POST',
      'color': InicioStyles.azul,
      'titulo': 'Registrar información',
      'descripcion':
          'Envía datos al servidor para crear nuevos registros o iniciar sesión.',
      'ejemplo': 'POST /pasajeros',
    },
    {
      'metodo': 'PUT',
      'color': Colors.orange,
      'titulo': 'Actualizar información',
      'descripcion':
          'Envía información para actualizar un recurso existente.',
      'ejemplo': 'PUT /pasajeros/{id_pasajero}',
    },
    {
      'metodo': 'PATCH',
      'color': InicioStyles.principal,
      'titulo': 'Modificar parcialmente',
      'descripcion':
          'Permite realizar un cambio específico en un recurso.',
      'ejemplo': 'PATCH /pasajeros/{id_pasajero}/desactivar',
    },
    {
      'metodo': 'DELETE',
      'color': InicioStyles.rojo,
      'titulo': 'Eliminar información',
      'descripcion':
          'Solicita la eliminación de un recurso del sistema.',
      'ejemplo': 'DELETE /pasajeros/{id_pasajero}',
    },
  ];

  final modulosApi = [
    {
      'nombre': 'Sistema y estado',
      'icono': Icons.monitor_heart_rounded,
      'descripcion': 'Información general y disponibilidad del backend.',
      'endpoints': [
        ['GET', '/', 'Muestra el inicio de la API.'],
        ['GET', '/salud', 'Comprueba el estado del servicio.'],
      ],
    },
    {
      'nombre': 'Técnicos',
      'icono': Icons.admin_panel_settings_rounded,
      'descripcion': 'Autenticación y administración del perfil del técnico.',
      'endpoints': [
        ['POST', '/tecnicos/login', 'Inicia sesión del técnico.'],
        [
          'GET',
          '/tecnicos/perfil',
          'Consulta el perfil del técnico autenticado.',
        ],
        ['PUT', '/tecnicos/perfil', 'Actualiza los datos del perfil.'],
      ],
    },
    {
      'nombre': 'Pasajeros',
      'icono': Icons.people_alt_rounded,
      'descripcion': 'Administración de los pasajeros registrados.',
      'endpoints': [
        ['GET', '/pasajeros', 'Consulta los pasajeros.'],
        ['POST', '/pasajeros', 'Registra un nuevo pasajero.'],
        ['PUT', '/pasajeros/{id_pasajero}', 'Edita los datos de un pasajero.'],
        [
          'DELETE',
          '/pasajeros/{id_pasajero}',
          'Solicita eliminar un pasajero.',
        ],
        [
          'PATCH',
          '/pasajeros/{id_pasajero}/desactivar',
          'Desactiva un pasajero.',
        ],
      ],
    },
    {
      'nombre': 'Juegos',
      'icono': Icons.sports_esports_rounded,
      'descripcion': 'Administración del catálogo de videojuegos.',
      'endpoints': [
        ['GET', '/catalogos/juegos', 'Consulta los juegos disponibles.'],
        ['POST', '/catalogos/juegos', 'Agrega un nuevo juego.'],
        ['PUT', '/catalogos/juegos/{id_juego}', 'Edita un juego existente.'],
        [
          'DELETE',
          '/catalogos/juegos/{id_juego}',
          'Solicita eliminar un juego.',
        ],
      ],
    },
    {
      'nombre': 'Música',
      'icono': Icons.music_note_rounded,
      'descripcion': 'Administración del catálogo musical.',
      'endpoints': [
        ['GET', '/catalogos/musicas', 'Consulta las canciones.'],
        ['POST', '/catalogos/musicas', 'Registra una canción.'],
        ['PUT', '/catalogos/musicas/{id_musica}', 'Actualiza una canción.'],
      ],
    },
    {
      'nombre': 'Películas',
      'icono': Icons.movie_rounded,
      'descripcion': 'Consulta y administración del catálogo de películas.',
      'endpoints': [
        [
          'GET',
          '/catalogos/peliculas',
          'Consulta películas para administración.',
        ],
        ['POST', '/catalogos/peliculas', 'Registra una película.'],
        [
          'GET',
          '/publico/catalogos/peliculas',
          'Consulta el catálogo público.',
        ],
        [
          'PUT',
          '/catalogos/peliculas/{id_pelicula}',
          'Actualiza una película.',
        ],
        [
          'DELETE',
          '/catalogos/peliculas/{id_pelicula}',
          'Solicita eliminar una película.',
        ],
      ],
    },
  ];

  final schemas = [
    {
      'nombre': 'LoginTecnico',
      'descripcion':
          'Estructura de datos utilizada para enviar las credenciales de inicio de sesión.',
    },
    {
      'nombre': 'NuevoPasajero',
      'descripcion':
          'Define los datos necesarios para registrar un pasajero.',
    },
    {
      'nombre': 'EditarPasajero',
      'descripcion': 'Define los datos utilizados para editar un pasajero.',
    },
    {
      'nombre': 'PerfilTecnicoActualizar',
      'descripcion':
          'Representa los datos enviados para actualizar el perfil del técnico.',
    },
    {
      'nombre': 'Body_agregar_juego_catalogos_juegos_post',
      'descripcion':
          'Estructura del cuerpo de la solicitud para agregar un juego.',
    },
    {
      'nombre': 'Body_editar_juego_catalogos_juegos__id_juego__put',
      'descripcion': 'Estructura de los datos para editar un juego.',
    },
    {
      'nombre': 'Body_registrar_musica_catalogos_musicas_post',
      'descripcion': 'Estructura de los datos para registrar música.',
    },
    {
      'nombre': 'Body_actualizar_musica_catalogos_musicas__id_musica__put',
      'descripcion': 'Estructura de los datos para actualizar música.',
    },
    {
      'nombre': 'Body_registrar_pelicula_catalogos_peliculas_post',
      'descripcion':
          'Estructura de los datos para registrar una película.',
    },
    {
      'nombre': 'Body_actualizar_pelicula_catalogos_peliculas__id_pelicula__put',
      'descripcion':
          'Estructura de los datos para actualizar una película.',
    },
    {
      'nombre': 'HTTPValidationError',
      'descripcion':
          'Formato de respuesta cuando los datos enviados no superan la validación.',
    },
    {
      'nombre': 'ValidationError',
      'descripcion':
          'Describe el error de validación de un campo específico.',
    },
  ];

  Color _colorMetodo(String metodo) {
    switch (metodo) {
      case 'GET':
        return InicioStyles.verde;
      case 'POST':
        return InicioStyles.azul;
      case 'PUT':
        return Colors.orange;
      case 'PATCH':
        return InicioStyles.principal;
      case 'DELETE':
        return InicioStyles.rojo;
      default:
        return InicioStyles.secundario;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          color: InicioStyles.fondo,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  primary: false,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1250),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _encabezado(),
                          const SizedBox(height: 25),
                          _presentacion(),
                          const SizedBox(height: 28),
                          _estadoApi(),
                          const SizedBox(height: 30),
                          _titulo(
                            'Infraestructura del sistema',
                            'Servicios, contenedores y puertos',
                          ),
                          const SizedBox(height: 15),
                          _servicios(constraints.maxWidth),
                          const SizedBox(height: 30),
                          _titulo(
                            'Métodos HTTP',
                            'Operaciones utilizadas para comunicarse con la API',
                          ),
                          const SizedBox(height: 15),
                          _metodosHttp(),
                          const SizedBox(height: 30),
                          _titulo(
                            'Módulos y endpoints de la API',
                            'Consulta las rutas, métodos HTTP y funciones de cada módulo',
                          ),
                          const SizedBox(height: 15),
                          _endpoints(),
                          const SizedBox(height: 30),
                          _titulo(
                            'Schemas de la API',
                            'Estructuras de datos y validaciones utilizadas por FastAPI',
                          ),
                          const SizedBox(height: 15),
                          _schemas(),
                          const SizedBox(height: 25),
                          _documentacion(),
                          const SizedBox(height: 22),
                          _pie(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _encabezado() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: InicioStyles.azul.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: InicioStyles.azul.withValues(alpha: 0.35),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.developer_board_rounded,
                size: 14,
                color: InicioStyles.azul,
              ),
              SizedBox(width: 6),
              Text(
                'ARQUITECTURA Y SISTEMA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: InicioStyles.azul,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [InicioStyles.principal, InicioStyles.azul],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.dashboard_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Panel principal',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                      color: InicioStyles.texto,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Técnico de Mantenimiento · Control a bordo',
                    style: InicioStyles.descripcion,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: InicioStyles.tarjeta(
                colorBorde: InicioStyles.azul.withValues(alpha: 0.4),
              ),
              child: const Text(
                'VERSIÓN 1.0.0',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                  color: InicioStyles.azul,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _presentacion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(27),
      decoration: BoxDecoration(
        gradient: InicioStyles.degradado,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: InicioStyles.principal.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.hub_rounded, color: Colors.white, size: 38),
          SizedBox(height: 15),
          Text(
            'API - Técnico de Mantenimiento',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Plataforma backend desarrollada con FastAPI para administrar '
            'técnicos, pasajeros y catálogos multimedia. Centraliza las '
            'operaciones y permite que Flutter consulte y gestione la información.',
            style: TextStyle(color: Colors.white, height: 1.6, fontSize: 14),
          ),
          SizedBox(height: 18),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              _Tecnologia('FASTAPI'),
              _Tecnologia('POSTGRESQL'),
              _Tecnologia('DOCKER'),
              _Tecnologia('FLUTTER'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _estadoApi() {
    final disponible = controller.apiDisponible;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: InicioStyles.tarjeta(
        colorBorde: controller.comprobando
            ? Colors.orange.withValues(alpha: 0.4)
            : disponible
                ? InicioStyles.verde.withValues(alpha: 0.4)
                : InicioStyles.rojo.withValues(alpha: 0.4),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: InicioStyles.icono(
              controller.comprobando
                  ? Colors.orange
                  : disponible
                      ? InicioStyles.verde
                      : InicioStyles.rojo,
            ),
            child: controller.comprobando
                ? const SizedBox(
                    width: 23,
                    height: 23,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.orange,
                    ),
                  )
                : Icon(
                    disponible
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_off_rounded,
                    color: disponible ? InicioStyles.verde : InicioStyles.rojo,
                    size: 24,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estado de la API',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: InicioStyles.texto,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.comprobando
                      ? 'Comprobando conexión...'
                      : controller.mensajeEstado,
                  style: InicioStyles.descripcion,
                ),
                const SizedBox(height: 2),
                Text(
                  'Última comprobación: ${controller.ultimaComprobacionTexto}',
                  style: const TextStyle(
                    color: InicioStyles.secundario,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Comprobar nuevamente',
            onPressed: controller.comprobando ? null : controller.comprobarApi,
            icon: const Icon(
              Icons.refresh_rounded,
              color: InicioStyles.azul,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  Widget _titulo(String titulo, String subtitulo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: InicioStyles.titulo()),
        const SizedBox(height: 4),
        Text(subtitulo, style: InicioStyles.descripcion),
      ],
    );
  }

  Widget _servicios(double ancho) {
    final servicios = controller.servicios;
    final anchoUtil = (ancho - 48).clamp(280.0, 1200.0);
    final columnas = anchoUtil >= 850 ? 3 : anchoUtil >= 550 ? 2 : 1;
    const espacio = 14.0;
    final anchoTarjeta = (anchoUtil - espacio * (columnas - 1)) / columnas;

    return Wrap(
      spacing: espacio,
      runSpacing: espacio,
      children: servicios.map((servicio) {
        final iconoTipo = servicio['icono']?.toString() ?? '';
        final color = iconoTipo == 'api'
            ? InicioStyles.azul
            : iconoTipo == 'media'
                ? InicioStyles.principal
                : InicioStyles.verde;

        final icono = iconoTipo == 'api'
            ? Icons.api_rounded
            : iconoTipo == 'media'
                ? Icons.perm_media_rounded
                : Icons.storage_rounded;

        return SizedBox(
          width: anchoTarjeta,
          child: Container(
            padding: const EdgeInsets.all(19),
            decoration: InicioStyles.tarjeta(
              colorBorde: color.withValues(alpha: 0.35),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: InicioStyles.icono(color),
                  child: Icon(icono, color: color, size: 25),
                ),
                const SizedBox(height: 14),
                Text(
                  servicio['nombre']?.toString() ?? '',
                  style: InicioStyles.titulo(size: 17),
                ),
                const SizedBox(height: 6),
                Text(
                  servicio['descripcion']?.toString() ?? '',
                  style: InicioStyles.descripcion,
                ),
                const SizedBox(height: 15),
                Text(
                  'Puerto ${servicio['puerto'] ?? ''}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  servicio['tipo']?.toString() ?? '',
                  style: const TextStyle(
                    color: InicioStyles.secundario,
                    fontSize: 11.5,
                  ),
                ),
                if (servicio['contenedor'] == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: InicioStyles.verde.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: InicioStyles.verde.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Text(
                        'Docker',
                        style: TextStyle(
                          color: InicioStyles.verde,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _metodosHttp() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 850
            ? 3
            : constraints.maxWidth >= 550
                ? 2
                : 1;
        const espacio = 12.0;
        final ancho =
            (constraints.maxWidth - espacio * (columnas - 1)) / columnas;

        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: metodos.map((metodo) {
            final color = (metodo['color'] as Color?) ?? InicioStyles.azul;
            final nombreMetodo = metodo['metodo']?.toString() ?? '';

            return SizedBox(
              width: ancho,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: InicioStyles.tarjeta(
                  colorBorde: color.withValues(alpha: 0.3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _insigniaMetodo(nombreMetodo),
                    const SizedBox(height: 12),
                    Text(
                      metodo['titulo']?.toString() ?? '',
                      style: const TextStyle(
                        color: InicioStyles.texto,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      metodo['descripcion']?.toString() ?? '',
                      style: InicioStyles.descripcion,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      metodo['ejemplo']?.toString() ?? '',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _insigniaMetodo(String metodo) {
    final color = _colorMetodo(metodo);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        metodo,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

Widget _endpoints() {
    return Column(
      children: modulosApi.map((modulo) {
        final endpoints = (modulo['endpoints'] as List?) ?? [];
        final iconoModulo =
            (modulo['icono'] as IconData?) ?? Icons.extension_rounded;

        return Container(
          margin: const EdgeInsets.only(bottom: 11),
          decoration: InicioStyles.tarjeta(),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: InicioStyles.azul,
                collapsedIconColor: InicioStyles.secundario,
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 7,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: InicioStyles.icono(InicioStyles.azul),
                  child: Icon(
                    iconoModulo,
                    color: InicioStyles.azul,
                    size: 23,
                  ),
                ),
                title: Text(
                  modulo['nombre']?.toString() ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: InicioStyles.texto,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  '${endpoints.length} endpoints · ${modulo['descripcion'] ?? ''}',
                  style: InicioStyles.descripcion,
                ),
                children: endpoints.map((endpoint) {
                  final lista = endpoint as List;
                  final metodo = lista[0]?.toString() ?? '';
                  final ruta = lista[1]?.toString() ?? '';
                  final descripcion = lista[2]?.toString() ?? '';

                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 9),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: InicioStyles.superficieAlterna,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: InicioStyles.borde),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 9,
                          runSpacing: 7,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _insigniaMetodo(metodo),
                            SelectableText(
                              ruta,
                              style: const TextStyle(
                                color: InicioStyles.texto,
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          descripcion,
                          style: InicioStyles.descripcion,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _schemas() {
    return Column(
      children: schemas.map((schema) {
        return Container(
          margin: const EdgeInsets.only(bottom: 9),
          decoration: InicioStyles.tarjeta(),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: InicioStyles.azul,
                collapsedIconColor: InicioStyles.secundario,
                leading: const Icon(
                  Icons.data_object_rounded,
                  color: InicioStyles.azul,
                ),
                title: Text(
                  schema['nombre'] ?? '',
                  style: const TextStyle(
                    color: InicioStyles.texto,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      schema['descripcion'] ?? '',
                      style: InicioStyles.descripcion,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }


  Widget _documentacion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: InicioStyles.tarjeta(
        colorBorde: InicioStyles.azul.withValues(alpha: 0.4),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: InicioStyles.icono(InicioStyles.azul),
            child: const Icon(
              Icons.menu_book_rounded,
              color: InicioStyles.azul,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Documentación de la API',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: InicioStyles.texto,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 6),
                SelectableText(
                  'http://192.168.184.11:8001/docs',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: InicioStyles.azul,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Documentación interactiva generada por Swagger UI y FastAPI. '
                  'Disponible desde la red del servidor.',
                  style: InicioStyles.descripcion,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pie() {
    return const Center(
      child: Text(
        'Sistema de gestión · Técnico de Mantenimiento · 2026',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: InicioStyles.secundario,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _Tecnologia extends StatelessWidget {
  final String nombre;

  const _Tecnologia(this.nombre);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        nombre,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 10.5,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}