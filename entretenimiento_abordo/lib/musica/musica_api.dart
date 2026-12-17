
import 'dart:convert';

import 'package:http/http.dart' as http;

class Cancion {
  final int idMusica;
  final String idExterno;
  final String titulo;
  final String artista;
  final String album;
  final String portada;
  final String urlPortada;
  final String urlReproduccion;
  final bool esMock;
  final bool mp3Disponible;
  final bool portadaDisponible;

  const Cancion({
    required this.idMusica,
    required this.idExterno,
    required this.titulo,
    required this.artista,
    required this.album,
    required this.portada,
    required this.urlPortada,
    required this.urlReproduccion,
    required this.esMock,
    required this.mp3Disponible,
    required this.portadaDisponible,
  });

  factory Cancion.fromJson(Map<String, dynamic> json) {
    // Obtener artistas.
    final artistasJson = json['artistas'];

    String artista;

    if (artistasJson is List) {
      artista = artistasJson
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .join(', ');
    } else {
      artista = artistasJson?.toString().trim() ?? '';
    }

    final idExterno =
        json['id_externo']?.toString().trim() ?? '';

    // Normalizar el nombre de la portada.
    final portadaOriginal =
        json['portada']?.toString().trim() ?? '';

    final nombrePortada =
        _obtenerNombreArchivo(portadaOriginal);

    final esMock = json['es_mock'] == true;

    final mp3Disponible =
        json['mp3_disponible'] == true && !esMock;

    final portadaDisponible =
        nombrePortada.isNotEmpty;

    // Construir la URL sin duplicar /imagenes/.
    final urlPortada = portadaDisponible
        ? '${MusicaApi.servidorImagenes}/imagenes/'
            '${Uri.encodeComponent(nombrePortada)}'
        : '';

    final urlReproduccion =
        '${MusicaApi.urlBase}/Audio/'
        '${Uri.encodeComponent(idExterno)}/stream';

    return Cancion(
      idMusica: (json['id_musica'] as num?)?.toInt() ?? 0,
      idExterno: idExterno,
      titulo: json['nombre']?.toString().trim().isNotEmpty == true
          ? json['nombre'].toString().trim()
          : 'Canción sin título',
      artista: artista.isEmpty
          ? 'Artista desconocido'
          : artista,
      album: json['album']?.toString().trim().isNotEmpty == true
          ? json['album'].toString().trim()
          : 'Sin álbum',
      portada: nombrePortada,
      urlPortada: urlPortada,
      urlReproduccion: urlReproduccion,
      esMock: esMock,
      mp3Disponible: mp3Disponible,
      portadaDisponible: portadaDisponible,
    );
  }

  // Admite:
  // archivo.webp
  // /imagenes/archivo.webp
  // imagenes/archivo.webp
  // URL completa del servidor de imágenes.
  static String _obtenerNombreArchivo(String valor) {
    if (valor.trim().isEmpty) {
      return '';
    }

    try {
      final uri = Uri.tryParse(valor);

      final ruta = uri != null && uri.hasScheme
          ? uri.path
          : valor;

      final segmentos = ruta
          .replaceAll('\\', '/')
          .split('/')
          .where((e) => e.isNotEmpty)
          .toList();

      if (segmentos.isEmpty) {
        return '';
      }

      return Uri.decodeComponent(segmentos.last).trim();
    } catch (e) {
      return '';
    }
  }

  String get nombrePlaylist =>
      album.trim().isEmpty ? 'Sin álbum' : album;
}

class MusicaApi {
  static const String urlBase =
      'http://192.168.50.73:8001';

  static const String servidorImagenes =
      'http://192.168.50.73:8097';

  final String token;

  MusicaApi({required this.token});

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Future<List<Cancion>> obtenerMusicas() async {
    final respuesta = await http
        .get(
          Uri.parse('$urlBase/catalogos/musicas'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 20));

    if (respuesta.statusCode == 401 ||
        respuesta.statusCode == 403) {
      throw Exception(
        'Tu sesión no está autorizada. '
        'Vuelve a iniciar sesión.',
      );
    }

    if (respuesta.statusCode != 200) {
      throw Exception(
        'Error al consultar el catálogo: '
        'HTTP ${respuesta.statusCode}',
      );
    }

    final dynamic datos = jsonDecode(
      utf8.decode(respuesta.bodyBytes),
    );

    if (datos is! Map<String, dynamic>) {
      throw Exception(
        'La respuesta del catálogo no es válida.',
      );
    }

    final lista = datos['musicas'];

    if (lista is! List) {
      throw Exception(
        'El servidor no devolvió la lista de canciones.',
      );
    }

    final canciones = lista
        .whereType<Map>()
        .map(
          (elemento) => Cancion.fromJson(
            Map<String, dynamic>.from(elemento),
          ),
        )
        .toList();

    // Diagnóstico de todas las portadas.
    for (final cancion in canciones) {
      print('========== PORTADA ==========');
      print('Canción: ${cancion.titulo}');
      print('Archivo: ${cancion.portada}');
      print('Disponible: ${cancion.portadaDisponible}');
      print('URL: ${cancion.urlPortada}');
      print('=============================');
    }

    return canciones;
  }
}
