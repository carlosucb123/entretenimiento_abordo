
import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginController {
  static const String urlBase = 'http://192.168.184.11:8001';

  static String? tokenTecnico;
  static Map<String, dynamic>? datosTecnico;

  String? validarNombre(String? nombre) {
    if (nombre == null || nombre.trim().isEmpty) {
      return 'Ingrese su nombre completo';
    }
    return null;
  }

  String? validarCelular(String? celular) {
    if (celular == null || celular.trim().isEmpty) {
      return 'Ingrese su número de celular';
    }
    if (celular.trim().length < 7) {
      return 'Ingrese un celular válido';
    }
    return null;
  }

  String? validarCorreo(String? correo) {
    if (correo == null || correo.trim().isEmpty) {
      return 'Ingrese su correo electrónico';
    }

    final expresion = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!expresion.hasMatch(correo.trim())) {
      return 'Ingrese un correo electrónico válido';
    }

    return null;
  }

  String? validarContrasena(String? contrasena) {
    if (contrasena == null || contrasena.isEmpty) {
      return 'Ingrese su contraseña';
    }
    return null;
  }

  String? validarCarnet(String? carnet) {
    if (carnet == null || carnet.trim().isEmpty) {
      return 'Ingrese su carnet de identidad';
    }
    return null;
  }

  Future<Map<String, dynamic>> iniciarSesion({
    required String nombre,
    required String celular,
    required String correo,
    required String contrasena,
    required String carnetIdentidad,
  }) async {
    final respuesta = await http
        .post(
          Uri.parse('$urlBase/tecnicos/login'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'nombre': nombre.trim(),
            'celular': celular.trim(),
            'correo': correo.trim(),
            'contrasena': contrasena,
            'carnet_identidad': carnetIdentidad.trim(),
          }),
        )
        .timeout(const Duration(seconds: 15));

    final dynamic contenido = jsonDecode(respuesta.body);

    if (respuesta.statusCode != 200) {
      String mensaje = 'No se pudo iniciar sesión';

      if (contenido is Map<String, dynamic>) {
        mensaje = contenido['detail']?.toString() ??
            contenido['mensaje']?.toString() ??
            mensaje;
      }

      throw Exception(mensaje);
    }

    if (contenido is! Map<String, dynamic>) {
      throw Exception('La respuesta del servidor no es válida');
    }

    final token = contenido['access_token'] ?? contenido['token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('El servidor no devolvió el token de acceso');
    }

    tokenTecnico = token.toString();

    final tecnico = contenido['tecnico'] ?? contenido['usuario'];

    if (tecnico is Map<String, dynamic>) {
      datosTecnico = tecnico;
    } else {
      datosTecnico = {
        'nombre': nombre.trim(),
        'celular': celular.trim(),
        'correo': correo.trim(),
        'carnet_identidad': carnetIdentidad.trim(),
      };
    }

    return contenido;
  }
}
