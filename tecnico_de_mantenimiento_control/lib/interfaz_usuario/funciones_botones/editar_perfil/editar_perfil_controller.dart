
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

class EditarPerfilController {
  final String apiUrl = LoginController.urlBase;

  Future<Map<String, dynamic>> obtenerPerfil() async {
    try {
      final respuesta = await http.get(
        Uri.parse('$apiUrl/tecnicos/perfil'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${LoginController.tokenTecnico}',
        },
      ).timeout(const Duration(seconds: 15));

      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);

        if (datos is Map<String, dynamic>) {
          return datos;
        }

        throw Exception('Respuesta del perfil no válida');
      }

      if (respuesta.statusCode == 401) {
        throw Exception('Sesión vencida. Inicia sesión nuevamente.');
      }

      throw Exception(
        'Error al consultar el perfil: ${respuesta.statusCode}',
      );
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('No se pudo conectar con el servidor');
    }
  }
}
