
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

  // DIRECCIÓN DE LA API
  static const String urlBase = 'http://192.168.184.11:8001';

  @override
  void dispose() {
    nombreController.dispose();
    ciController.dispose();
    celularController.dispose();
    super.dispose();
  }

  // VALIDAR DATOS Y CONECTAR CON POSTGRESQL MEDIANTE FASTAPI
  Future<void> _iniciarSesion() async {
    if (_iniciandoSesion) return;

    final nombre = nombreController.text.trim();
    final ci = ciController.text.trim();
    final celular = celularController.text.trim();

    if (nombre.isEmpty || ci.isEmpty || celular.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos para ingresar.'),
        ),
      );
      return;
    }

    setState(() {
      _iniciandoSesion = true;
    });

    try {
      final respuesta = await http
          .post(
            Uri.parse('$urlBase/pasajeros/login'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'nombre': nombre,
              'carnet_identidad': ci,
              'numero_celular': celular,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final datos = jsonDecode(respuesta.body);

      if (!mounted) return;

      if (respuesta.statusCode == 200) {
        final pasajero = datos['pasajero'];

        final int idPasajero =
            (pasajero['id_pasajero'] as num).toInt();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PortalPrincipal(
              idPasajero: idPasajero,
            ),
          ),
        );
      } else if (respuesta.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Datos incorrectos o pasajero no registrado.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        final mensaje = datos is Map
            ? datos['detail']?.toString() ?? 'No se pudo iniciar sesión.'
            : 'No se pudo iniciar sesión.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensaje),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo conectar con el servidor. Comprueba la conexión.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _iniciandoSesion = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstilosColores.fondo,
      body: Row(
        children: [
          // MITAD IZQUIERDA: FONDO Y LOGO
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
                  child: Image.asset(
                    'images_entretenimiento_abordo/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),

          // MITAD DERECHA: FORMULARIO
          Expanded(
            flex: 1,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: 460,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 35,
                    vertical: 40,
                  ),
                  decoration: BoxDecoration(
                    color: EstilosColores.fondoSecundario,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: EstilosColores.bordes.withOpacity(0.5),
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
                      const SizedBox(height: 8),
                      Text(
                        'Ingresa tus datos para desbloquear el portal multimedia.',
                        style: EstiloColoresLetras.descripcion,
                      ),
                      const SizedBox(height: 28),

                      // NOMBRE
                      Text(
                        'Nombre completo',
                        style: EstiloColoresLetras.descripcion.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CampoTexto(
                        controller: nombreController,
                        etiqueta: 'Ej. Carlos Fernandez',
                        icono: Icons.person_outline,
                      ),
                      const SizedBox(height: 20),

                      // CI
                      Text(
                        'N° de CI / Documento',
                        style: EstiloColoresLetras.descripcion.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CampoTexto(
                        controller: ciController,
                        etiqueta: 'Ej. 8492014',
                        icono: Icons.badge_outlined,
                      ),
                      const SizedBox(height: 20),

                      // CELULAR
                      Text(
                        'N° de celular',
                        style: EstiloColoresLetras.descripcion.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CampoTexto(
                        controller: celularController,
                        etiqueta: 'Ej. 71234567',
                        icono: Icons.phone_outlined,
                      ),
                      const SizedBox(height: 32),

                      // BOTÓN INGRESAR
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
