
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

// ==================================================
// CONFIGURACIÓN DE SERVIDORES
// ==================================================

class JuegosConfiguracion {
  static const String servidorApi = 'http://192.168.50.73:8001';

  static const String servidorJuegos = 'http://192.168.50.73:8090';

  static const String rutaCatalogo = '/catalogos/juegos';

  static const Duration tiempoEspera = Duration(seconds: 20);
}

// ==================================================
// MODELO DE JUEGO
// ==================================================

class Juego {
  final int idJuego;
  final String titulo;
  final String categoriaFiltro;
  final String subcategoria;
  final String descripcionCorta;
  final String imagen;
  final String urlJuego;
  final bool activo;

  const Juego({
    required this.idJuego,
    required this.titulo,
    required this.categoriaFiltro,
    required this.subcategoria,
    required this.descripcionCorta,
    required this.imagen,
    required this.urlJuego,
    required this.activo,
  });

  // ------------------------------------------------
  // CONVERTIR JSON A OBJETO JUEGO
  // ------------------------------------------------

  factory Juego.fromJson(Map<String, dynamic> json) {
    return Juego(
      idJuego: _convertirEntero(json['id_juego']),
      titulo: _convertirTexto(json['titulo']),
      categoriaFiltro: _convertirTexto(json['categoria_filtro']),
      subcategoria: _convertirTexto(json['subcategoria']),
      descripcionCorta: _convertirTexto(json['descripcion_corta']),
      imagen: _convertirTexto(json['imagen']),
      urlJuego: _convertirTexto(json['url_juego']),
      activo: json['activo'] == true,
    );
  }

  static int _convertirEntero(dynamic valor) {
    if (valor is int) return valor;

    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }

  static String _convertirTexto(dynamic valor) {
    return valor?.toString().trim() ?? '';
  }

  // ==================================================
  // CONSTRUIR URL DE LA PORTADA
  // ==================================================

  String get imagenUrl {
    if (imagen.trim().isEmpty) return '';

    final valor = imagen.trim();

    // Si la base de datos ya contiene una URL completa.
    if (valor.startsWith('http://') ||
        valor.startsWith('https://')) {
      return valor;
    }

    String ruta = valor;

    // Adaptar las rutas antiguas de la base de datos.
    if (ruta.startsWith('imagenes_juegos/')) {
      ruta = ruta.replaceFirst(
        'imagenes_juegos/',
        'imagenes/juegos/',
      );
    }

    // Eliminar barras iniciales repetidas.
    ruta = ruta.replaceFirst(RegExp(r'^/+'), '');

    // Construir URL del servidor Game Center.
    return '${JuegosConfiguracion.servidorJuegos}/$ruta';
  }

  // ==================================================
  // CONSTRUIR URL DEL VIDEOJUEGO
  // ==================================================

  String get juegoUrl {
    if (urlJuego.trim().isEmpty) return '';

    final valor = urlJuego.trim();

    if (valor.startsWith('http://') ||
        valor.startsWith('https://')) {
      return valor;
    }

    final ruta = valor.replaceFirst(RegExp(r'^/+'), '');

    return '${JuegosConfiguracion.servidorJuegos}/$ruta';
  }

  // ==================================================
  // DISPONIBILIDAD DE LA PORTADA
  // ==================================================

  bool get tienePortada => imagenUrl.isNotEmpty;

  // ==================================================
  // DISPONIBILIDAD DE LA DIRECCIÓN DEL JUEGO
  // ==================================================

  bool get tieneUrlJuego => juegoUrl.isNotEmpty;
}

// ==================================================
// RESPUESTA DEL CATÁLOGO
// ==================================================

class RespuestaJuegos {
  final int total;
  final List<Juego> juegos;

  const RespuestaJuegos({
    required this.total,
    required this.juegos,
  });

  factory RespuestaJuegos.fromJson(Map<String, dynamic> json) {
    final dynamic lista = json['juegos'];

    if (lista is! List) {
      throw const FormatException(
        'La API no devolvió una lista válida de videojuegos.',
      );
    }

    final List<Juego> juegos = lista
        .whereType<Map<String, dynamic>>()
        .map((elemento) => Juego.fromJson(elemento))
        .toList();

    return RespuestaJuegos(
      total: int.tryParse(json['total']?.toString() ?? '') ??
          juegos.length,
      juegos: juegos,
    );
  }
}

// ==================================================
// SERVICIO DE CONSULTA DE JUEGOS
// ==================================================

class JuegosApi {
  static Future<RespuestaJuegos> consultarJuegos({
    required String token,
  }) async {
    final tokenLimpio = token.trim();

    if (tokenLimpio.isEmpty) {
      throw Exception(
        'No existe un token de pasajero válido. Inicia sesión nuevamente.',
      );
    }

    final uri = Uri.parse(
      '${JuegosConfiguracion.servidorApi}'
      '${JuegosConfiguracion.rutaCatalogo}',
    );

    try {
      final respuesta = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $tokenLimpio',
            },
          )
          .timeout(JuegosConfiguracion.tiempoEspera);

      // --------------------------------------------
      // RESPUESTA CORRECTA
      // --------------------------------------------

      if (respuesta.statusCode == 200) {
        final dynamic datos = jsonDecode(
          utf8.decode(respuesta.bodyBytes),
        );

        if (datos is! Map<String, dynamic>) {
          throw const FormatException(
            'La respuesta de la API no tiene el formato esperado.',
          );
        }

        return RespuestaJuegos.fromJson(datos);
      }

      // --------------------------------------------
      // SESIÓN NO AUTORIZADA
      // --------------------------------------------

      if (respuesta.statusCode == 401 ||
          respuesta.statusCode == 403) {
        throw Exception(
          'Tu sesión no está autorizada. Vuelve a iniciar sesión.',
        );
      }

      // --------------------------------------------
      // OTROS ERRORES HTTP
      // --------------------------------------------

      throw Exception(
        'Error al consultar el catálogo de juegos. '
        'Código HTTP: ${respuesta.statusCode}.',
      );
    } on TimeoutException {
      throw Exception(
        'El servidor tardó demasiado en responder. Intenta nuevamente.',
      );
    } on FormatException {
      throw Exception(
        'La respuesta del servidor contiene datos inválidos.',
      );
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception(
        'No se pudo conectar con el servidor de entretenimiento.',
      );
    }
  }
}
