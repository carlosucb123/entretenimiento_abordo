
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CatalogoPeliculasController extends ChangeNotifier {
  // =========================================================
  // CONFIGURACIÓN DEL SERVIDOR
  // =========================================================

  static const String baseUrl = 'http://192.168.184.11:8001';
  static const String mediaUrl = 'http://192.168.184.11:8080';

  final String token;

  CatalogoPeliculasController({required this.token});

  // =========================================================
  // VARIABLES
  // =========================================================

  List<Map<String, dynamic>> peliculas = [];

  bool cargando = false;
  bool guardando = false;

  String? error;

  // =========================================================
  // CABECERAS HTTP
  // =========================================================

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  // =========================================================
  // CONSULTAR PELÍCULAS
  // =========================================================

  Future<void> cargarPeliculas() async {
    cargando = true;
    error = null;
    notifyListeners();

    try {
      final respuesta = await http.get(
        Uri.parse('$baseUrl/catalogos/peliculas'),
        headers: _headers,
      );

      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);

        peliculas = List<Map<String, dynamic>>.from(
          (datos['peliculas'] ?? []).map(
            (pelicula) => Map<String, dynamic>.from(pelicula),
          ),
        );

        debugPrint('Películas cargadas: ${peliculas.length}');
      } else if (respuesta.statusCode == 401 ||
          respuesta.statusCode == 403) {
        error = 'Sesión no autorizada. Verifica el token del técnico.';
      } else {
        error = 'Error ${respuesta.statusCode}: ${respuesta.body}';
        debugPrint(error);
      }
    } catch (e) {
      error = 'No se pudo conectar con el servidor: $e';
      debugPrint(error);
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  // =========================================================
  // REGISTRAR PELÍCULA
  // PORTADA Y TRÁILER OBLIGATORIOS
  // =========================================================

  Future<bool> registrarPelicula({
    required String titulo,
    required String categoria,
    required String descripcion,
    required Uint8List portadaBytes,
    required String portadaNombre,
    required Uint8List trailerBytes,
    required String trailerNombre,
  }) async {
    guardando = true;
    error = null;
    notifyListeners();

    try {
      final solicitud = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/catalogos/peliculas'),
      );

      solicitud.headers.addAll(_headers);

      solicitud.fields['titulo'] = titulo.trim();
      solicitud.fields['categoria'] = categoria.trim();
      solicitud.fields['descripcion'] = descripcion.trim();

      // PORTADA
      solicitud.files.add(
        http.MultipartFile.fromBytes(
          'portada',
          portadaBytes,
          filename: portadaNombre,
        ),
      );

      // TRÁILER
      solicitud.files.add(
        http.MultipartFile.fromBytes(
          'archivo_trailer',
          trailerBytes,
          filename: trailerNombre,
        ),
      );

      final respuesta = await solicitud.send();
      final cuerpo = await respuesta.stream.bytesToString();

      if (respuesta.statusCode == 200 ||
          respuesta.statusCode == 201) {
        debugPrint('Película registrada correctamente.');

        await cargarPeliculas();
        return true;
      }

      error = 'Error ${respuesta.statusCode}: $cuerpo';

      debugPrint('========== ERROR REGISTRAR PELÍCULA ==========');
      debugPrint('Código HTTP: ${respuesta.statusCode}');
      debugPrint('Respuesta API: $cuerpo');
      debugPrint('==============================================');

      return false;
    } catch (e) {
      error = 'Error al registrar la película: $e';
      debugPrint(error);
      return false;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }

  // =========================================================
  // ACTUALIZAR PELÍCULA
  // PORTADA Y TRÁILER OPCIONALES
  // =========================================================

  Future<bool> actualizarPelicula({
    required int idPelicula,
    required String titulo,
    required String categoria,
    required String descripcion,
    Uint8List? portadaBytes,
    String? portadaNombre,
    Uint8List? trailerBytes,
    String? trailerNombre,
  }) async {
    guardando = true;
    error = null;
    notifyListeners();

    try {
      final solicitud = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/catalogos/peliculas/$idPelicula'),
      );

      solicitud.headers.addAll(_headers);

      solicitud.fields['titulo'] = titulo.trim();
      solicitud.fields['categoria'] = categoria.trim();
      solicitud.fields['descripcion'] = descripcion.trim();

      // NUEVA PORTADA (SI SE SELECCIONÓ)
      if (portadaBytes != null && portadaNombre != null) {
        solicitud.files.add(
          http.MultipartFile.fromBytes(
            'portada',
            portadaBytes,
            filename: portadaNombre,
          ),
        );
      }

      // NUEVO TRÁILER (SI SE SELECCIONÓ)
      if (trailerBytes != null && trailerNombre != null) {
        solicitud.files.add(
          http.MultipartFile.fromBytes(
            'archivo_trailer',
            trailerBytes,
            filename: trailerNombre,
          ),
        );
      }

      final respuesta = await solicitud.send();
      final cuerpo = await respuesta.stream.bytesToString();

      if (respuesta.statusCode == 200) {
        debugPrint('Película $idPelicula actualizada correctamente.');

        await cargarPeliculas();
        return true;
      }

      error = 'Error ${respuesta.statusCode}: $cuerpo';

      debugPrint('========== ERROR ACTUALIZAR PELÍCULA ==========');
      debugPrint('ID: $idPelicula');
      debugPrint('Código HTTP: ${respuesta.statusCode}');
      debugPrint('Respuesta API: $cuerpo');
      debugPrint('================================================');

      return false;
    } catch (e) {
      error = 'Error al actualizar la película: $e';
      debugPrint(error);
      return false;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }

  // =========================================================
  // DESACTIVAR PELÍCULA
  // ELIMINACIÓN LÓGICA EN POSTGRESQL
  // =========================================================

  Future<bool> eliminarPelicula(int idPelicula) async {
    guardando = true;
    error = null;
    notifyListeners();

    try {
      final respuesta = await http.delete(
        Uri.parse('$baseUrl/catalogos/peliculas/$idPelicula'),
        headers: _headers,
      );

      if (respuesta.statusCode == 200) {
        debugPrint('Película $idPelicula desactivada correctamente.');

        await cargarPeliculas();
        return true;
      }

      error = 'Error ${respuesta.statusCode}: ${respuesta.body}';

      debugPrint('========== ERROR DESACTIVAR PELÍCULA ==========');
      debugPrint('ID: $idPelicula');
      debugPrint('Código HTTP: ${respuesta.statusCode}');
      debugPrint('Respuesta API: ${respuesta.body}');
      debugPrint('================================================');

      return false;
    } catch (e) {
      error = 'Error al desactivar la película: $e';
      debugPrint(error);
      return false;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }
}
