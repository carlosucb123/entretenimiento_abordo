
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'peliculas.dart';

class PeliculasApi {
  static const String urlBase =
      'http://192.168.184.11:8001';

  static const String endpoint =
      '/publico/catalogos/peliculas';

  static Future<List<Pelicula>> obtenerPeliculas() async {
    final uri = Uri.parse('$urlBase$endpoint');

    try {
      final respuesta = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (respuesta.statusCode == 200) {
        final Map<String, dynamic> datos =
            jsonDecode(utf8.decode(respuesta.bodyBytes));

        final List<dynamic> lista =
            datos['peliculas'] as List<dynamic>? ?? [];

        return lista
            .map(
              (elemento) => Pelicula.fromJson(
                elemento as Map<String, dynamic>,
              ),
            )
            .toList();
      }

      throw Exception(
        'Error del servidor: ${respuesta.statusCode}',
      );
    } catch (e) {
      throw Exception('No se pudieron cargar las películas: $e');
    }
  }
}

