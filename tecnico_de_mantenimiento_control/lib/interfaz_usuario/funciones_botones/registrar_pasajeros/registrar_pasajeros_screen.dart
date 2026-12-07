import 'package:flutter/material.dart';
import 'registrar_pasajeros_controller.dart';
import 'registrar_pasajeros_styles.dart';

class RegistrarPasajerosScreen extends StatefulWidget {
  const RegistrarPasajerosScreen({super.key});

  @override
  State<RegistrarPasajerosScreen> createState() =>
      _RegistrarPasajerosScreenState();
}

class _RegistrarPasajerosScreenState
    extends State<RegistrarPasajerosScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _celularController = TextEditingController();
  final _carnetController = TextEditingController();

  final _controller = RegistrarPasajerosController();

  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _celularController.dispose();
    _carnetController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    final error = await _controller.registrarPasajero(
      nombre: _nombreController.text,
      celular: _celularController.text,
      carnet: _carnetController.text,
    );

    if (!mounted) return;

    setState(() => _cargando = false);

    if (error == null) {
      _nombreController.clear();
      _celularController.clear();
      _carnetController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text('Pasajero registrado correctamente.')),
            ],
          ),
          backgroundColor: const Color(0xFF059669),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(child: Text(error)),
            ],
          ),
          backgroundColor: const Color(0xFFE11D48),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ETIQUETA DE MÓDULO
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: RegistrarPasajerosStyles.secondary
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: RegistrarPasajerosStyles.secondary
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.airline_seat_recline_normal_rounded,
                      size: 14,
                      color: RegistrarPasajerosStyles.secondary,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'ALTA DE PASAJERO A BORDO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: RegistrarPasajerosStyles.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              const Text(
                'Registrar pasajeros',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                  color: RegistrarPasajerosStyles.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Introduce los datos del pasajero para habilitar su acceso a la plataforma de entretenimiento.',
                style: TextStyle(
                  fontSize: 14,
                  color: RegistrarPasajerosStyles.textSecondary,
                ),
              ),
              const SizedBox(height: 26),

              // TARJETA PRINCIPAL DEL FORMULARIO
              Container(
                padding: const EdgeInsets.all(30),
                decoration: RegistrarPasajerosStyles.cardDecoration(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  RegistrarPasajerosStyles.primary,
                                  RegistrarPasajerosStyles.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person_add_alt_1_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Información del pasajero',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: RegistrarPasajerosStyles.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Todos los campos son obligatorios',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: RegistrarPasajerosStyles.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      const Divider(
                        color: RegistrarPasajerosStyles.border,
                        height: 1,
                      ),
                      const SizedBox(height: 24),

                      // 1. NOMBRE COMPLETO
                      TextFormField(
                        controller: _nombreController,
                        style: const TextStyle(
                          color: RegistrarPasajerosStyles.textPrimary,
                        ),
                        textCapitalization: TextCapitalization.words,
                        enabled: !_cargando,
                        decoration: RegistrarPasajerosStyles.campo(
                          'Nombre completo',
                          Icons.person_outline_rounded,
                          hint: 'Ej. María Elena Rojas',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el nombre del pasajero';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // 2. NÚMERO DE CELULAR
                      TextFormField(
                        controller: _celularController,
                        style: const TextStyle(
                          color: RegistrarPasajerosStyles.textPrimary,
                        ),
                        keyboardType: TextInputType.phone,
                        enabled: !_cargando,
                        decoration: RegistrarPasajerosStyles.campo(
                          'Número de celular',
                          Icons.phone_android_outlined,
                          hint: 'Ej. 71548920',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el número de celular';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // 3. CARNET DE IDENTIDAD
                      TextFormField(
                        controller: _carnetController,
                        style: const TextStyle(
                          color: RegistrarPasajerosStyles.textPrimary,
                        ),
                        textCapitalization: TextCapitalization.characters,
                        enabled: !_cargando,
                        decoration: RegistrarPasajerosStyles.campo(
                          'Carnet de identidad',
                          Icons.badge_outlined,
                          hint: 'Ej. 6849201-LP',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa el carnet de identidad';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 28),

                      // BOTÓN DE REGISTRO CON DEGRADADO
                      Container(
                        width: double.infinity,
                        decoration:
                            RegistrarPasajerosStyles.buttonGradientDecoration(
                          disabled: _cargando,
                        ),
                        child: ElevatedButton.icon(
                          onPressed: _cargando ? null : _registrar,
                          icon: _cargando
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_rounded, size: 20),
                          label: Text(
                            _cargando
                                ? 'REGISTRANDO PASAJERO...'
                                : 'REGISTRAR PASAJERO',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.9,
                            ),
                          ),
                          style:
                              RegistrarPasajerosStyles.transparentButtonStyle(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}