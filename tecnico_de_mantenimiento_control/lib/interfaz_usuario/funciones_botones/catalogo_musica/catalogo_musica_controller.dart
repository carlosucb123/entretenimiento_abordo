
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CatalogoMusicaController extends ChangeNotifier {
  static const String baseUrl = 'http://192.168.184.11:8001';

  final String token;

  CatalogoMusicaController({
    required this.token,
  });

  List<Map<String, dynamic>> musicas = [];

  PlatformFile? archivoMp3;
  PlatformFile? archivoPortada;

  bool cargando = false;
  bool registrando = false;

  String? error;

  Map<String, String> get headers => {
        'Authorization': 'Bearer $token',
      };

  // --------------------------------------------------
  // SELECCIONAR MP3
  // --------------------------------------------------

  Future<void> seleccionarMp3() async {
    try {
      final resultado = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['mp3'],
      );

      if (resultado == null) return;

      archivoMp3 = resultado;
      error = null;
      notifyListeners();
    } catch (e) {
      error = 'Error al seleccionar MP3: $e';
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // SELECCIONAR PORTADA
  // --------------------------------------------------

  Future<void> seleccionarPortada() async {
    try {
      final resultado = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (resultado == null) return;

      archivoPortada = resultado;
      error = null;
      notifyListeners();
    } catch (e) {
      error = 'Error al seleccionar portada: $e';
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // LEER ARCHIVO
  // --------------------------------------------------

  Future<List<int>> _leerArchivo(PlatformFile archivo) async {
    return await archivo.readAsBytes();
  }

  // --------------------------------------------------
  // CONSULTAR CATALOGO
  // --------------------------------------------------

  Future<bool> cargarMusicas() async {
    cargando = true;
    error = null;
    notifyListeners();

    try {
      final respuesta = await http.get(
        Uri.parse('$baseUrl/catalogos/musicas'),
        headers: headers,
      );

      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(
          utf8.decode(respuesta.bodyBytes),
        );

        final lista = datos is List ? datos : datos['musicas'];

        if (lista is! List) {
          throw Exception(
            'La respuesta del servidor no contiene una lista.',
          );
        }

        musicas = lista
            .map(
              (elemento) => Map<String, dynamic>.from(elemento),
            )
            .toList();

        return true;
      }

      error = 'Error al consultar música: ${respuesta.statusCode}';
      return false;
    } catch (e) {
      error = 'No se pudo consultar el catálogo: $e';
      return false;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // REGISTRAR CANCION
  // --------------------------------------------------

  Future<bool> registrarMusica({
    required String nombre,
    required String artistas,
    String album = '',
  }) async {
    if (nombre.trim().isEmpty || artistas.trim().isEmpty) {
      error = 'El nombre y los artistas son obligatorios.';
      notifyListeners();
      return false;
    }

    if (archivoMp3 == null || archivoPortada == null) {
      error = 'Selecciona el MP3 y la portada.';
      notifyListeners();
      return false;
    }

    registrando = true;
    error = null;
    notifyListeners();

    try {
      final archivoMp3Seleccionado = archivoMp3!;
      final archivoPortadaSeleccionado = archivoPortada!;

      final bytesMp3 = await _leerArchivo(
        archivoMp3Seleccionado,
      );

      final bytesPortada = await _leerArchivo(
        archivoPortadaSeleccionado,
      );

      final solicitud = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/catalogos/musicas'),
      );

      solicitud.headers['Authorization'] = 'Bearer $token';

      solicitud.fields['nombre'] = nombre.trim();
      solicitud.fields['artistas'] = artistas.trim();
      solicitud.fields['album'] = album.trim();

      solicitud.files.add(
        http.MultipartFile.fromBytes(
          'archivo_mp3',
          bytesMp3,
          filename: archivoMp3Seleccionado.name,
        ),
      );

      solicitud.files.add(
        http.MultipartFile.fromBytes(
          'portada',
          bytesPortada,
          filename: archivoPortadaSeleccionado.name,
        ),
      );

      final respuesta = await solicitud.send();
      final respuestaTexto =
          await respuesta.stream.bytesToString();

      if (respuesta.statusCode == 200 ||
          respuesta.statusCode == 201) {
        archivoMp3 = null;
        archivoPortada = null;

        await cargarMusicas();
        return true;
      }

      error = 'Error ${respuesta.statusCode}: $respuestaTexto';
      return false;
    } catch (e) {
      error = 'Error al registrar canción: $e';
      return false;
    } finally {
      registrando = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // ACTUALIZAR CANCION
  // --------------------------------------------------

  Future<bool> actualizarMusica({
    required int idMusica,
    required String nombre,
    required String artistas,
    String album = '',
  }) async {
    if (nombre.trim().isEmpty || artistas.trim().isEmpty) {
      error = 'El nombre y los artistas son obligatorios.';
      notifyListeners();
      return false;
    }

    registrando = true;
    error = null;
    notifyListeners();

    try {
      final solicitud = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/catalogos/musicas/$idMusica'),
      );

      solicitud.headers['Authorization'] = 'Bearer $token';

      solicitud.fields['nombre'] = nombre.trim();
      solicitud.fields['artistas'] = artistas.trim();
      solicitud.fields['album'] = album.trim();

      // Enviar MP3 nuevo solamente si se seleccionó.
      if (archivoMp3 != null) {
        final archivoSeleccionado = archivoMp3!;
        final bytesMp3 = await _leerArchivo(
          archivoSeleccionado,
        );

        solicitud.files.add(
          http.MultipartFile.fromBytes(
            'archivo_mp3',
            bytesMp3,
            filename: archivoSeleccionado.name,
          ),
        );
      }

      // Enviar portada nueva solamente si se seleccionó.
      if (archivoPortada != null) {
        final archivoSeleccionado = archivoPortada!;
        final bytesPortada = await _leerArchivo(
          archivoSeleccionado,
        );

        solicitud.files.add(
          http.MultipartFile.fromBytes(
            'portada',
            bytesPortada,
            filename: archivoSeleccionado.name,
          ),
        );
      }

      final respuesta = await solicitud.send();
      final respuestaTexto =
          await respuesta.stream.bytesToString();

      if (respuesta.statusCode == 200) {
        archivoMp3 = null;
        archivoPortada = null;

        await cargarMusicas();
        return true;
      }

      error = 'Error ${respuesta.statusCode}: $respuestaTexto';
      return false;
    } catch (e) {
      error = 'Error al actualizar canción: $e';
      return false;
    } finally {
      registrando = false;
      notifyListeners();
    }
  }

  // --------------------------------------------------
  // LIMPIAR ARCHIVOS
  // --------------------------------------------------

  void limpiarArchivos() {
    archivoMp3 = null;
    archivoPortada = null;
    error = null;
    notifyListeners();
  }
}
