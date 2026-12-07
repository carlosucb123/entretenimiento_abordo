import 'package:flutter/material.dart';
import 'login_controller.dart';
import 'login_styles.dart';
import '../interfaz_usuario/interfaz_usuario_screen.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = LoginController();

  // Controladores de los cinco campos
  final _nombreController = TextEditingController();
  final _celularController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _carnetController = TextEditingController();

  bool _ocultarContrasena = true;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _celularController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _carnetController.dispose();
    super.dispose();
  }

  // INICIAR SESIÓN
  
Future<void> _iniciarSesion() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    _cargando = true;
  });

  try {
    final resultado = await _controller.iniciarSesion(
      nombre: _nombreController.text.trim(),
      celular: _celularController.text.trim(),
      correo: _correoController.text.trim(),
      contrasena: _contrasenaController.text,
      carnetIdentidad: _carnetController.text.trim(),
    );

    if (!mounted) return;

    final tecnico = resultado['tecnico'];

    final nombre = tecnico is Map<String, dynamic>
        ? tecnico['nombre'] ?? 'Técnico'
        : 'Técnico';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bienvenido a bordo, $nombre'),
        backgroundColor: const Color(0xFF059669),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const InterfazUsuarioScreen(),
      ),
    );

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          e.toString().replaceFirst('Exception: ', ''),
        ),
        backgroundColor: const Color(0xFFE11D48),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _cargando = false;
      });
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LoginStyles.background,
      body: Container(
        decoration: LoginStyles.backgroundDecoration(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: LoginStyles.cardDecoration(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ETIQUETA SUPERIOR DE SISTEMA
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: LoginStyles.secondary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flight_takeoff_rounded,
                              size: 14,
                              color: LoginStyles.secondary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'IFE MAINTENANCE HUB',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: LoginStyles.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // LOGO CON DEGRADADO MORADO-AZUL
                      Container(
                        width: 72,
                        height: 72,
                        decoration: LoginStyles.logoBadgeDecoration(),
                        child: const Icon(
                          Icons.engineering_rounded,
                          size: 38,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Técnico de Mantenimiento',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                          color: LoginStyles.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        'Autenticación de cabina y control de plataforma a bordo',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: LoginStyles.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // 1. NOMBRE
                      TextFormField(
                        controller: _nombreController,
                        style: const TextStyle(color: LoginStyles.textPrimary),
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        enabled: !_cargando,
                        decoration: LoginStyles.inputDecoration(
                          label: 'Nombre completo',
                          hint: 'Ej. Carlos Fernández',
                          icon: Icons.person_outline_rounded,
                        ),
                        validator: _controller.validarNombre,
                      ),

                      const SizedBox(height: 16),

                      // 2. CARNET DE IDENTIDAD
                      TextFormField(
                        controller: _carnetController,
                        style: const TextStyle(color: LoginStyles.textPrimary),
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.characters,
                        enabled: !_cargando,
                        decoration: LoginStyles.inputDecoration(
                          label: 'Carnet de identidad',
                          hint: 'Ej. 6849201-LP',
                          icon: Icons.badge_outlined,
                        ),
                        validator: _controller.validarCarnet,
                      ),

                      const SizedBox(height: 16),

                      // 3. CELULAR
                      TextFormField(
                        controller: _celularController,
                        style: const TextStyle(color: LoginStyles.textPrimary),
                        keyboardType: TextInputType.phone,
                        enabled: !_cargando,
                        decoration: LoginStyles.inputDecoration(
                          label: 'Número de celular',
                          hint: 'Ej. +591 71548920',
                          icon: Icons.phone_android_outlined,
                        ),
                        validator: _controller.validarCelular,
                      ),

                      const SizedBox(height: 16),

                      // 4. CORREO
                      TextFormField(
                        controller: _correoController,
                        style: const TextStyle(color: LoginStyles.textPrimary),
                        keyboardType: TextInputType.emailAddress,
                        enabled: !_cargando,
                        decoration: LoginStyles.inputDecoration(
                          label: 'Correo electrónico',
                          hint: 'tecnico@aerolinea.com',
                          icon: Icons.alternate_email_rounded,
                        ),
                        validator: _controller.validarCorreo,
                      ),

                      const SizedBox(height: 16),

                      // 5. CONTRASEÑA
                      TextFormField(
                        controller: _contrasenaController,
                        style: const TextStyle(color: LoginStyles.textPrimary),
                        obscureText: _ocultarContrasena,
                        enabled: !_cargando,
                        decoration: LoginStyles.inputDecoration(
                          label: 'Contraseña',
                          hint: '••••••••••••',
                          icon: Icons.lock_outline_rounded,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _ocultarContrasena
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: LoginStyles.textSecondary,
                            ),
                            onPressed: _cargando
                                ? null
                                : () {
                                    setState(() {
                                      _ocultarContrasena = !_ocultarContrasena;
                                    });
                                  },
                          ),
                        ),
                        validator: _controller.validarContrasena,
                      ),

                      const SizedBox(height: 28),

                      // BOTÓN INICIAR SESIÓN CON DEGRADADO MORADO-AZUL
                      Container(
                        width: double.infinity,
                        decoration: LoginStyles.buttonGradientDecoration(
                          disabled: _cargando,
                        ),
                        child: ElevatedButton(
                          style: LoginStyles.transparentButtonStyle(),
                          onPressed: _cargando ? null : _iniciarSesion,
                          child: _cargando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.login_rounded, size: 20),
                                    SizedBox(width: 10),
                                    Text(
                                      'INICIAR SESIÓN',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // PIE DE PÁGINA INFORMATIVO
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: LoginStyles.inputFill.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: LoginStyles.borderSubtle,
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 18,
                              color: LoginStyles.primary,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '¿No tienes una cuenta? Solicita tus credenciales al administrador del sistema.',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: LoginStyles.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}