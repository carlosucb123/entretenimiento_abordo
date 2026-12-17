
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:entretenimiento_abordo/principal/conjunto/principal_home.dart';
import 'package:entretenimiento_abordo/estilos_importante/boton_personalizado.dart';
import 'package:entretenimiento_abordo/estilos_importante/campo_texto.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class LoginUsuarios extends StatefulWidget {
  const LoginUsuarios({super.key});

  @override
  State<LoginUsuarios> createState() => _LoginUsuariosState();
}

class _LoginUsuariosState extends State<LoginUsuarios> {
  final nombreController = TextEditingController();
  final ciController = TextEditingController();
  final celularController = TextEditingController();

  bool _iniciandoSesion = false;

  static const String urlBase = 'http://192.168.50.73:8001';

  @override
  void dispose() {
    nombreController.dispose();
    ciController.dispose();
    celularController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (_iniciandoSesion) return;

    final nombre = nombreController.text.trim();
    final ci = ciController.text.trim();
    final celular = celularController.text.trim();

    if (nombre.isEmpty || ci.isEmpty || celular.isEmpty) {
      _mostrarMensaje('Completa todos los campos para ingresar.');
      return;
    }

    setState(() {
      _iniciandoSesion = true;
    });

    try {
      final respuesta = await http
          .post(
            Uri.parse('$urlBase/pasajeros/login'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'nombre': nombre,
              'carnet_identidad': ci,
              'numero_celular': celular,
            }),
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('========== RESPUESTA LOGIN ==========');
      debugPrint('ESTADO HTTP: ${respuesta.statusCode}');

      dynamic datos;

      try {
        datos = jsonDecode(respuesta.body);

        if (datos is Map) {
          final copia = Map<String, dynamic>.from(datos);

          if (copia.containsKey('access_token')) {
            copia['access_token'] = '[TOKEN OCULTO]';
          }

          debugPrint('JSON RECIBIDO: ${jsonEncode(copia)}');
        } else {
          debugPrint('RESPUESTA RECIBIDA: ${respuesta.body}');
        }
      } on FormatException {
        debugPrint('RESPUESTA NO JSON: ${respuesta.body}');

        if (mounted) {
          _mostrarMensaje(
            'El servidor devolvió una respuesta no válida.',
          );
        }
        return;
      }

      if (!mounted) return;

      if (respuesta.statusCode == 200) {
        if (datos is! Map) {
          _mostrarMensaje(
            'La respuesta del servidor no tiene el formato esperado.',
          );
          return;
        }

        final pasajero = datos['pasajero'];
        final tokenRecibido = datos['access_token'];

        if (pasajero is! Map) {
          _mostrarMensaje(
            'El servidor autorizó el acceso, pero no devolvió los datos del pasajero.',
          );
          return;
        }

        if (tokenRecibido is! String ||
            tokenRecibido.trim().isEmpty) {
          debugPrint(
            'ERROR: La respuesta HTTP 200 no contiene un access_token válido.',
          );

          debugPrint(
            'CLAVES RECIBIDAS: ${datos.keys.toList()}',
          );

          _mostrarMensaje(
            'El servidor autorizó el acceso, pero no devolvió el token JWT.',
          );
          return;
        }

        final idRecibido = pasajero['id_pasajero'];

        if (idRecibido is! num || idRecibido <= 0) {
          _mostrarMensaje(
            'El identificador del pasajero no es válido.',
          );
          return;
        }

        final int idPasajero = idRecibido.toInt();
        final String token = tokenRecibido.trim();

        debugPrint('LOGIN CORRECTO');
        debugPrint('ID DEL PASAJERO: $idPasajero');
        debugPrint('TOKEN JWT RECIBIDO CORRECTAMENTE.');

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PortalPrincipal(
              idPasajero: idPasajero,
              token: token,
            ),
          ),
        );
      } else if (respuesta.statusCode == 401) {
        _mostrarMensaje(
          'Datos incorrectos o pasajero no registrado.',
        );
      } else {
        final mensaje = datos is Map
            ? datos['detail']?.toString() ??
                'No se pudo iniciar sesión.'
            : 'No se pudo iniciar sesión.';

        _mostrarMensaje(mensaje);
      }
    } catch (error, stackTrace) {
      debugPrint('ERROR DE LOGIN: $error');
      debugPrint('DETALLE: $stackTrace');

      if (!mounted) return;

      String mensaje = 'No se pudo conectar con el servidor.';

      if (error.toString().contains('TimeoutException')) {
        mensaje = 'El servidor tardó demasiado en responder.';
      }

      _mostrarMensaje(mensaje);
    } finally {
      if (mounted) {
        setState(() {
          _iniciandoSesion = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _construirLogo() {
    return Image.asset(
      'images_entretenimiento_abordo/logo.png',
      fit: BoxFit.contain,
    );
  }

  Widget _construirFormulario({
    required bool esMovil,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        maxWidth: 460,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: esMovil ? 22 : 35,
        vertical: esMovil ? 28 : 40,
      ),
      decoration: BoxDecoration(
        color: EstilosColores.fondoSecundario,
        borderRadius: BorderRadius.circular(esMovil ? 18 : 20),
        border: Border.all(
          color: EstilosColores.bordes.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bienvenido a bordo',
            style: EstiloColoresLetras.titulo,
          ),
          const SizedBox(height: 10),
          Text(
            'Ingresa tus datos para desbloquear el portal multimedia.',
            style: EstiloColoresLetras.descripcion,
          ),

          const SizedBox(height: 28),

          _etiqueta('Nombre completo'),
          const SizedBox(height: 9),
          CampoTexto(
            controller: nombreController,
            etiqueta: 'Ej. Carlos Fernandez',
            icono: Icons.person_outline,
          ),

          const SizedBox(height: 22),

          _etiqueta('N° de CI / Documento'),
          const SizedBox(height: 9),
          CampoTexto(
            controller: ciController,
            etiqueta: 'Ej. 8492014',
            icono: Icons.badge_outlined,
          ),

          const SizedBox(height: 22),

          _etiqueta('N° de celular'),
          const SizedBox(height: 9),
          CampoTexto(
            controller: celularController,
            etiqueta: 'Ej. 71234567',
            icono: Icons.phone_outlined,
          ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: BotonPersonalizado(
              texto: _iniciandoSesion
                  ? 'Verificando...'
                  : 'Ingresar',
              alPresionar: _iniciarSesion,
            ),
          ),
        ],
      ),
    );
  }

  Widget _etiqueta(String texto) {
    return Text(
      texto,
      style: EstiloColoresLetras.descripcion.copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _construirVistaMovil() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 125,
                    width: 210,
                    child: _construirLogo(),
                  ),

                  const SizedBox(height: 22),

                  _construirFormulario(esMovil: true),

                  const SizedBox(height: 20),

                  Text(
                    'ENTRETENIMIENTO A BORDO',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _construirVistaEscritorio() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Container(
            height: double.infinity,
            decoration: const BoxDecoration(
              color: EstilosColores.fondo,
              image: DecorationImage(
                image: AssetImage(
                  'images_entretenimiento_abordo/image 1.png',
                ),
                fit: BoxFit.cover,
                opacity: 0.35,
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: _construirLogo(),
              ),
            ),
          ),
        ),

        Expanded(
          flex: 1,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: _construirFormulario(esMovil: false),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstilosColores.fondo,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return _construirVistaMovil();
          }

          return _construirVistaEscritorio();
        },
      ),
    );
  }
}
