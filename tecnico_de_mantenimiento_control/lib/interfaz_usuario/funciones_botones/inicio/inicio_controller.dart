
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class InicioController extends ChangeNotifier {
  static const String apiUrl = 'http://192.168.184.11:8001';
  static const String multimediaUrl = 'http://192.168.184.11:8080';

  bool comprobando = false;
  bool apiDisponible = false;
  String mensajeEstado = 'Sin comprobar';
  DateTime? ultimaComprobacion;

  Future<void> comprobarApi() async {
    if (comprobando) return;

    comprobando = true;
    notifyListeners();

    try {
      final respuesta = await http
          .get(Uri.parse('$apiUrl/salud'))
          .timeout(const Duration(seconds: 6));

      apiDisponible = respuesta.statusCode == 200;
      mensajeEstado =
          apiDisponible ? 'API disponible' : 'API no disponible';
    } catch (_) {
      apiDisponible = false;
      mensajeEstado = 'No se pudo conectar';
    } finally {
      ultimaComprobacion = DateTime.now();
      comprobando = false;
      notifyListeners();
    }
  }

  final List<Map<String, dynamic>> servicios = [
    {
      'nombre': 'FastAPI',
      'descripcion': 'Servidor de operaciones y lógica del sistema',
      'puerto': '8001',
      'tipo': 'Servicio backend',
      'contenedor': false,
      'icono': 'api',
    },
    {
      'nombre': 'Nginx',
      'descripcion': 'Distribución de imágenes, portadas y vídeos',
      'puerto': '8080',
      'tipo': 'Servidor multimedia',
      'contenedor': false,
      'icono': 'media',
    },
    {
      'nombre': 'PostgreSQL',
      'descripcion': 'Almacenamiento de datos del sistema',
      'puerto': '5432',
      'tipo': 'Contenedor Docker',
      'contenedor': true,
      'icono': 'database',
    },
  ];

  final List<Map<String, dynamic>> modulos = [
    {
      'nombre': 'Técnicos',
      'descripcion': 'Autenticación, inicio de sesión y perfiles',
      'operaciones': '3 endpoints',
      'icono': 'admin',
    },
    {
      'nombre': 'Pasajeros',
      'descripcion': 'Registro, consulta, edición y desactivación',
      'operaciones': '5 endpoints',
      'icono': 'people',
    },
    {
      'nombre': 'Juegos',
      'descripcion': 'Consulta, registro, edición y eliminación',
      'operaciones': '4 endpoints',
      'icono': 'games',
    },
    {
      'nombre': 'Música',
      'descripcion': 'Consulta, registro y actualización',
      'operaciones': '3 endpoints',
      'icono': 'music',
    },
    {
      'nombre': 'Películas',
      'descripcion': 'Catálogo público y administración multimedia',
      'operaciones': '5 endpoints',
      'icono': 'movie',
    },
  ];

  String get ultimaComprobacionTexto {
    if (ultimaComprobacion == null) return 'Todavía no comprobado';

    final hora = ultimaComprobacion!;
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    final s = hora.second.toString().padLeft(2, '0');

    return '$h:$m:$s';
  }

  @override
  void dispose() {
    super.dispose();
  }
}
