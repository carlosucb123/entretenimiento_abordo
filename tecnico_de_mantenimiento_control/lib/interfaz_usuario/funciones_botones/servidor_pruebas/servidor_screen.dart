
import 'package:flutter/material.dart';
import 'servidor_controller.dart';
import 'servidor_styles.dart';

class ServidorScreen extends StatefulWidget {
  const ServidorScreen({super.key});

  @override
  State<ServidorScreen> createState() => _ServidorScreenState();
}

class _ServidorScreenState extends State<ServidorScreen> {
  final ServidorController _controller = ServidorController();

  Map<String, dynamic>? estado;
  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    consultarEstado();
  }

  Future<void> consultarEstado() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final resultado = await _controller.obtenerEstado();

      if (!mounted) return;

      setState(() {
        estado = resultado;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final conectado = estado != null && error == null;

    return Scaffold(
      backgroundColor: ServidorStyles.fondo,
      appBar: AppBar(
        title: const Text('Estado del servidor'),
        backgroundColor: ServidorStyles.fondo,
        foregroundColor: ServidorStyles.texto,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: cargando
                ? const CircularProgressIndicator()
                : error != null
                    ? _construirError()
                    : _construirEstado(conectado),
          ),
        ),
      ),
    );
  }

  Widget _construirEstado(bool conectado) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.dns_rounded,
          size: 65,
          color: ServidorStyles.principal,
        ),
        const SizedBox(height: 20),
        const Text(
          'Información del servidor IFE',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ServidorStyles.texto,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: ServidorStyles.tarjetaDecoration(),
          child: Column(
            children: [
              Icon(
                conectado
                    ? Icons.check_circle_rounded
                    : Icons.error_rounded,
                color: conectado
                    ? Colors.green
                    : Colors.red,
                size: 45,
              ),
              const SizedBox(height: 10),
              Text(
                conectado ? 'Servidor conectado' : 'Servidor desconectado',
                style: const TextStyle(
                  color: ServidorStyles.texto,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(height: 30),
              _dato('Estado API', estado?['estado']?.toString() ?? 'No disponible'),
              _dato('Base de datos', estado?['base_datos']?.toString() ?? 'No disponible'),
              _dato('Dirección', '192.168.184.11:8001'),
              _dato('Tecnología', 'FastAPI + PostgreSQL'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: consultarEstado,
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar estado'),
          style: ElevatedButton.styleFrom(
            backgroundColor: ServidorStyles.principal,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _dato(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: ServidorStyles.secundario,
            ),
          ),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: ServidorStyles.texto,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirError() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.cloud_off_rounded,
          color: Colors.red,
          size: 55,
        ),
        const SizedBox(height: 15),
        const Text(
          'No se pudo conectar con el servidor',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ServidorStyles.texto,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          error ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ServidorStyles.secundario,
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: consultarEstado,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      ],
    );
  }
}
