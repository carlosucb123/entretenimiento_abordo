
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class CatalogoJuegosController extends ChangeNotifier {
  static const String baseUrl = 'http://192.168.184.11:8001';
  static const String urlImagenes = 'http://192.168.184.11:8097';

  final String token;

  CatalogoJuegosController({required this.token});

  List<Map<String, dynamic>> juegos = [];

  bool cargando = false;
  bool guardando = false;
  String? error;

  PlatformFile? archivoImagen;

  Map<String, String> get headers => {
        'Authorization': 'Bearer $token',
      };

  // Seleccionar portada desde Windows
  Future<void> seleccionarImagen() async {
    try {
      final resultado = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (resultado == null) return;

      archivoImagen = resultado;
      error = null;
      notifyListeners();
    } catch (e) {
      error = 'No se pudo seleccionar la portada: $e';
      notifyListeners();
    }
  }

  // Limpiar selección al cerrar o abrir el formulario
  void limpiarImagenSeleccionada() {
    archivoImagen = null;
    notifyListeners();
  }

  Future<bool> cargarJuegos() async {
    cargando = true;
    error = null;
    notifyListeners();

    try {
      final respuesta = await http.get(
        Uri.parse('$baseUrl/catalogos/juegos'),
        headers: headers,
      );

      if (respuesta.statusCode != 200) {
        error = 'Error al consultar juegos: ${respuesta.statusCode}';
        return false;
      }

      final datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
      final lista = datos is List ? datos : datos['juegos'];

      if (lista is! List) {
        throw Exception('El servidor no devolvió una lista de juegos.');
      }

      juegos = lista
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      return true;
    } catch (e) {
      error = 'No se pudo consultar el catálogo: $e';
      return false;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  // Registrar o editar juego con portada opcional
  Future<bool> guardarJuego({
    int? idJuego,
    required String titulo,
    required String categoria,
    String? subcategoria,
    String? descripcion,
    String? urlJuego,
  }) async {
    if (titulo.trim().isEmpty || categoria.trim().isEmpty) {
      error = 'El título y la categoría son obligatorios.';
      notifyListeners();
      return false;
    }

    guardando = true;
    error = null;
    notifyListeners();

    PlatformFile? imagenSeleccionada = archivoImagen;

    try {
      final bool esEdicion = idJuego != null;

      final uri = esEdicion
          ? Uri.parse('$baseUrl/catalogos/juegos/$idJuego')
          : Uri.parse('$baseUrl/catalogos/juegos');

      final solicitud = http.MultipartRequest(
        esEdicion ? 'PUT' : 'POST',
        uri,
      );

      solicitud.headers['Authorization'] = 'Bearer $token';

      solicitud.fields.addAll({
        'titulo': titulo.trim(),
        'categoria_filtro': categoria.trim(),
        'subcategoria': _limpiar(subcategoria) ?? '',
        'descripcion_corta': _limpiar(descripcion) ?? '',
        'url_juego': _limpiar(urlJuego) ?? '',
      });

      // La portada solamente se envía si se seleccionó una.
      if (imagenSeleccionada != null) {
        final bytes = await imagenSeleccionada.readAsBytes();

        solicitud.files.add(
          http.MultipartFile.fromBytes(
            'imagen',
            bytes,
            filename: imagenSeleccionada.name,
          ),
        );
      }

      final respuestaEnviada = await solicitud.send();
      final respuesta = await http.Response.fromStream(respuestaEnviada);

      if (respuesta.statusCode == 200 ||
          respuesta.statusCode == 201) {
        archivoImagen = null;
        await cargarJuegos();
        return true;
      }

      error = 'Error ${respuesta.statusCode}: ${respuesta.body}';
      return false;
    } catch (e) {
      error = 'Error al guardar el juego: $e';
      return false;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }

  Future<bool> eliminarJuego(int idJuego) async {
    error = null;

    try {
      final respuesta = await http.delete(
        Uri.parse('$baseUrl/catalogos/juegos/$idJuego'),
        headers: headers,
      );

      if (respuesta.statusCode == 200) {
        await cargarJuegos();
        return true;
      }

      error = 'Error al desactivar juego: ${respuesta.statusCode}';
      notifyListeners();
      return false;
    } catch (e) {
      error = 'No se pudo desactivar el juego: $e';
      notifyListeners();
      return false;
    }
  }

  String? _limpiar(String? valor) {
    final texto = valor?.trim() ?? '';
    return texto.isEmpty ? null : texto;
  }
}
