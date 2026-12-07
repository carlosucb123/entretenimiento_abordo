
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

class RegistrarPasajerosController {
  Future<String?> registrarPasajero({
    required String nombre,
    required String celular,
    required String carnet,
  }) async {
    try {
      final token = LoginController.tokenTecnico;

      if (token == null || token.isEmpty) {
        return 'La sesión ha expirado. Inicia sesión nuevamente.';
      }

      final url = Uri.parse(
        '${LoginController.urlBase}/pasajeros',
      );

      final respuesta = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'nombre': nombre.trim(),
          'numero_celular': celular.trim(),
          'carnet_identidad': carnet.trim(),
        }),
      );

      if (respuesta.statusCode == 200 ||
          respuesta.statusCode == 201) {
        return null;
      }

      try {
        final datos = jsonDecode(respuesta.body);
        return datos['detail']?.toString() ??
            'No se pudo registrar el pasajero.';
      } catch (_) {
        return 'Error del servidor: ${respuesta.statusCode}';
      }
    } catch (e) {
      return 'No se pudo conectar con el servidor. Verifica la conexión.';
    }
  }
}
