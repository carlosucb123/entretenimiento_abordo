
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

class ServidorController {
  final String apiUrl = LoginController.urlBase;

  Future<Map<String, dynamic>> obtenerEstado() async {
    try {
      final respuesta = await http
          .get(
            Uri.parse('$apiUrl/salud'),
            headers: {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (respuesta.statusCode == 200) {
        final contenido = jsonDecode(respuesta.body);

        if (contenido is Map<String, dynamic>) {
          return contenido;
        }

        throw Exception('Respuesta del servidor no válida');
      }

      throw Exception(
        'Error del servidor: ${respuesta.statusCode}',
      );
    } catch (e) {
      throw Exception('No se pudo conectar: $e');
    }
  }
}
