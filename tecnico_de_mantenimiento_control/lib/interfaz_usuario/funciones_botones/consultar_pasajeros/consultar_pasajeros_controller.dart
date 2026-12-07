import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

class ConsultarPasajerosController {
  final String apiUrl = LoginController.urlBase;

  List<dynamic> pasajeros = [];
  bool cargando = false;
  String? error;

  Future<void> consultarPasajeros() async {
    cargando = true;
    error = null;

    try {
      final token = LoginController.tokenTecnico;

      if (token == null || token.isEmpty) {
        throw Exception('Debe iniciar sesión nuevamente.');
      }

      final respuesta = await http.get(
        Uri.parse('$apiUrl/pasajeros'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      final contenido = jsonDecode(respuesta.body);

      if (respuesta.statusCode == 200) {
        if (contenido is List) {
          pasajeros = contenido;
        } else if (contenido is Map) {
          final lista = contenido['pasajeros'] ??
              contenido['usuarios'] ??
              contenido['data'] ??
              contenido['items'];

          if (lista is List) {
            pasajeros = lista;
          } else {
            throw Exception('Formato de respuesta no válido.');
          }
        } else {
          throw Exception('Formato de respuesta no válido.');
        }
      } else if (respuesta.statusCode == 401) {
        throw Exception('Sesión no válida. Inicie sesión nuevamente.');
      } else {
        throw Exception(
          contenido is Map
              ? contenido['detail']?.toString() ??
                  'Error al consultar pasajeros (${respuesta.statusCode}).'
              : 'Error al consultar pasajeros (${respuesta.statusCode}).',
        );
      }
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      cargando = false;
    }
  }
}