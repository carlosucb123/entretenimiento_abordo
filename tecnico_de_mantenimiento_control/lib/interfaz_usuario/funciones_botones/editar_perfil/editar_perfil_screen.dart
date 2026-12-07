
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tecnico_de_mantenimiento_control/login/login_controller.dart';

class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({super.key});

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  Map<String, dynamic>? perfil;
  bool cargando = true;
  bool guardando = false;
  String? error;

  final nombreController = TextEditingController();
  final carnetController = TextEditingController();
  final correoController = TextEditingController();
  final celularController = TextEditingController();

  @override
  void initState() {
    super.initState();
    obtenerPerfil();
  }

  @override
  void dispose() {
    nombreController.dispose();
    carnetController.dispose();
    correoController.dispose();
    celularController.dispose();
    super.dispose();
  }

  Future<void> obtenerPerfil() async {
    try {
      final respuesta = await http.get(
        Uri.parse('${LoginController.urlBase}/tecnicos/perfil'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${LoginController.tokenTecnico}',
        },
      ).timeout(const Duration(seconds: 15));

      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);

        if (!mounted) return;

        setState(() {
          perfil = datos;
          nombreController.text = datos['nombre'] ?? '';
          carnetController.text = datos['carnet_identidad'] ?? '';
          correoController.text = datos['correo'] ?? '';
          celularController.text = datos['celular'] ?? '';
          cargando = false;
          error = null;
        });
      } else {
        if (!mounted) return;
        setState(() {
          cargando = false;
          error = 'No se pudo obtener el perfil (${respuesta.statusCode})';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        cargando = false;
        error = 'No se pudo conectar con el servidor';
      });
    }
  }

  Future<void> actualizarPerfil() async {
    if (nombreController.text.trim().isEmpty ||
        carnetController.text.trim().isEmpty ||
        correoController.text.trim().isEmpty) {
      mostrarMensaje('Completa nombre, carnet y correo.');
      return;
    }

    setState(() {
      guardando = true;
    });

    try {
      final respuesta = await http.put(
        Uri.parse('${LoginController.urlBase}/tecnicos/perfil'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${LoginController.tokenTecnico}',
        },
        body: jsonEncode({
          'nombre': nombreController.text.trim(),
          'carnet_identidad': carnetController.text.trim(),
          'correo': correoController.text.trim(),
          'celular': celularController.text.trim().isEmpty
              ? null
              : celularController.text.trim(),
        }),
      ).timeout(const Duration(seconds: 15));

      final datos = jsonDecode(respuesta.body);

      if (!mounted) return;

      if (respuesta.statusCode == 200) {
        setState(() {
          perfil = datos['perfil'];
          guardando = false;
        });

        mostrarMensaje(datos['mensaje'] ?? 'Perfil actualizado correctamente');
      } else {
        setState(() {
          guardando = false;
        });

        mostrarMensaje(
          datos['detail'] ?? 'No se pudo actualizar el perfil',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        guardando = false;
      });

      mostrarMensaje('Error de conexión con el servidor.');
    }
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Widget campo(
    String titulo,
    TextEditingController controller,
    IconData icono, {
    TextInputType tipo = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: tipo,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: titulo,
          labelStyle: const TextStyle(color: Colors.white60),
          prefixIcon: Icon(icono, color: Colors.blueAccent),
          filled: true,
          fillColor: const Color(0xFF172033),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF293548)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF293548)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blueAccent),
          ),
        ),
      ),
    );
  }

  Widget datoPerfil(String titulo, String? valor, IconData icono) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF172033),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF293548)),
      ),
      child: Row(
        children: [
          Icon(icono, color: Colors.blueAccent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  valor == null || valor.isEmpty ? 'No registrado' : valor,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0B1120),
      padding: const EdgeInsets.all(25),
      child: cargando
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            cargando = true;
                          });
                          obtenerPerfil();
                        },
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 650),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mi perfil',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Información del técnico que inició sesión',
                            style: TextStyle(color: Colors.white54),
                          ),
                          const SizedBox(height: 25),
                          datoPerfil(
                            'Nombre completo',
                            perfil!['nombre']?.toString(),
                            Icons.person_outline,
                          ),
                          datoPerfil(
                            'Carnet de identidad',
                            perfil!['carnet_identidad']?.toString(),
                            Icons.credit_card_outlined,
                          ),
                          datoPerfil(
                            'Correo electrónico',
                            perfil!['correo']?.toString(),
                            Icons.email_outlined,
                          ),
                          datoPerfil(
                            'Celular',
                            perfil!['celular']?.toString(),
                            Icons.phone_outlined,
                          ),

                          const SizedBox(height: 15),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) {
                                    return StatefulBuilder(
                                      builder: (context, actualizarDialogo) {
                                        return AlertDialog(
                                          backgroundColor: const Color(0xFF172033),
                                          title: const Text(
                                            'Editar mi perfil',
                                            style: TextStyle(color: Colors.white),
                                          ),
                                          content: SizedBox(
                                            width: 450,
                                            child: SingleChildScrollView(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  campo(
                                                    'Nombre completo',
                                                    nombreController,
                                                    Icons.person_outline,
                                                  ),
                                                  campo(
                                                    'Carnet de identidad',
                                                    carnetController,
                                                    Icons.credit_card_outlined,
                                                  ),
                                                  campo(
                                                    'Correo electrónico',
                                                    correoController,
                                                    Icons.email_outlined,
                                                    tipo: TextInputType.emailAddress,
                                                  ),
                                                  campo(
                                                    'Celular',
                                                    celularController,
                                                    Icons.phone_outlined,
                                                    tipo: TextInputType.phone,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: guardando
                                                  ? null
                                                  : () => Navigator.pop(dialogContext),
                                              child: const Text('Cancelar'),
                                            ),
                                            ElevatedButton.icon(
                                              onPressed: guardando
                                                  ? null
                                                  : () async {
                                                      actualizarDialogo(() {});
                                                      await actualizarPerfil();

                                                      if (!mounted) return;

                                                      if (perfil != null &&
                                                          !guardando) {
                                                        Navigator.pop(dialogContext);
                                                      }
                                                    },
                                              icon: guardando
                                                  ? const SizedBox(
                                                      width: 16,
                                                      height: 16,
                                                      child: CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                      ),
                                                    )
                                                  : const Icon(Icons.save_outlined),
                                              label: const Text('Guardar cambios'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Editar perfil'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
