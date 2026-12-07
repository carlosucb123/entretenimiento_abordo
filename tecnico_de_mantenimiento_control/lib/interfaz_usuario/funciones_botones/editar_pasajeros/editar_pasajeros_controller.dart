import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

class EditarPasajerosController {
  final String apiUrl = LoginController.urlBase;

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization':
            'Bearer ${LoginController.tokenTecnico ?? ''}',
      };

  Future<List<dynamic>> consultarPasajeros() async {
    final respuesta = await http.get(
      Uri.parse('$apiUrl/pasajeros'),
      headers: headers,
    ).timeout(const Duration(seconds: 15));

    final contenido = jsonDecode(respuesta.body);

    if (respuesta.statusCode == 401) {
      throw Exception('Sesión vencida. Inicie sesión nuevamente.');
    }

    if (respuesta.statusCode != 200) {
      throw Exception('No se pudieron consultar los pasajeros.');
    }

    if (contenido is List) {
      return contenido;
    }

    if (contenido is Map) {
      final lista = contenido['pasajeros'] ??
          contenido['usuarios'] ??
          contenido['data'];
      if (lista is List) {
        return lista;
      }
    }

    throw Exception('La respuesta del servidor no es válida.');
  }

  Future<void> editarPasajero({
    required int id,
    required String nombre,
    required String carnet,
    required String celular,
  }) async {
    final respuesta = await http.put(
      Uri.parse('$apiUrl/pasajeros/$id'),
      headers: headers,
      body: jsonEncode({
        'nombre': nombre.trim(),
        'carnet_identidad': carnet.trim(),
        'numero_celular': celular.trim(),
      }),
    ).timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 401) {
      throw Exception('Sesión vencida. Inicie sesión nuevamente.');
    }

    if (respuesta.statusCode != 200) {
      final contenido = jsonDecode(respuesta.body);
      throw Exception(
        contenido is Map
            ? contenido['detail']?.toString() ?? 'No se pudo editar.'
            : 'No se pudo editar el pasajero.',
      );
    }
  }

  // ELIMINAR DEFINITIVAMENTE AL PASAJERO
  Future<void> eliminarPasajero(int id) async {
    final respuesta = await http.delete(
      Uri.parse('$apiUrl/pasajeros/$id'),
      headers: headers,
    ).timeout(const Duration(seconds: 15));

    if (respuesta.statusCode == 401) {
      throw Exception('Sesión vencida. Inicie sesión nuevamente.');
    }

    if (respuesta.statusCode != 200) {
      final contenido = jsonDecode(respuesta.body);
      throw Exception(
        contenido is Map
            ? contenido['detail']?.toString() ?? 'No se pudo eliminar.'
            : 'No se pudo eliminar el pasajero.',
      );
    }
  }
}