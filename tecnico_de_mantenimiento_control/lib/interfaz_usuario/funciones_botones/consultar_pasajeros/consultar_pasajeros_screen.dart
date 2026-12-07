import 'package:flutter/material.dart';
import 'consultar_pasajeros_controller.dart';
import 'consultar_pasajeros_styles.dart';

class ConsultarPasajerosScreen extends StatefulWidget {
  const ConsultarPasajerosScreen({super.key});

  @override
  State<ConsultarPasajerosScreen> createState() =>
      _ConsultarPasajerosScreenState();
}

class _ConsultarPasajerosScreenState
    extends State<ConsultarPasajerosScreen> {
  final controller = ConsultarPasajerosController();

  @override
  void initState() {
    super.initState();
    consultar();
  }

  Future<void> consultar() async {
    setState(() {
      controller.cargando = true;
      controller.error = null;
    });

    await controller.consultarPasajeros();

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConsultarPasajerosStyles.fondo,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0A0D18),
        foregroundColor: ConsultarPasajerosStyles.texto,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: ConsultarPasajerosStyles.borde,
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: ConsultarPasajerosStyles.principal
                    .withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: ConsultarPasajerosStyles.principal
                      .withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.people_alt_rounded,
                size: 18,
                color: ConsultarPasajerosStyles.secundario,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Consultar pasajeros',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: ConsultarPasajerosStyles.texto,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: controller.cargando ? null : consultar,
              icon: const Icon(
                Icons.refresh_rounded,
                color: ConsultarPasajerosStyles.secundario,
              ),
              tooltip: 'Actualizar lista',
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.4, -0.5),
            radius: 1.3,
            colors: [
              Color(0xFF150E30),
              Color(0xFF080B16),
              ConsultarPasajerosStyles.fondo,
            ],
          ),
        ),
        child: _construirContenido(),
      ),
    );
  }

  Widget _construirContenido() {
    if (controller.cargando) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: ConsultarPasajerosStyles.secundario,
            ),
            SizedBox(height: 14),
            Text(
              'Sincronizando pasajeros a bordo...',
              style: TextStyle(
                color: ConsultarPasajerosStyles.textoSecundario,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      );
    }

    if (controller.error != null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: ConsultarPasajerosStyles.tarjeta,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF43F5E).withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFF43F5E).withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    color: Color(0xFFF43F5E),
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No se pudo cargar la lista',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ConsultarPasajerosStyles.texto,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: ConsultarPasajerosStyles.textoSecundario,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  decoration: ConsultarPasajerosStyles.botonDegradado,
                  child: ElevatedButton.icon(
                    onPressed: consultar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text(
                      'REINTENTAR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (controller.pasajeros.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: ConsultarPasajerosStyles.tarjeta,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.airline_seat_recline_normal_rounded,
                color: ConsultarPasajerosStyles.secundario,
                size: 44,
              ),
              const SizedBox(height: 12),
              const Text(
                'No hay pasajeros registrados',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: ConsultarPasajerosStyles.texto,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Los pasajeros que des de alta aparecerán aquí.',
                style: ConsultarPasajerosStyles.detalle,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CABECERA CON CONTADOR
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Registro de pasajeros',
                    style: ConsultarPasajerosStyles.titulo,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Listado sincronizado con entretenimiento_db',
                    style: ConsultarPasajerosStyles.detalle,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ConsultarPasajerosStyles.secundario
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: ConsultarPasajerosStyles.secundario
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.groups_rounded,
                      size: 18,
                      color: ConsultarPasajerosStyles.secundario,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Total: ${controller.pasajeros.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: ConsultarPasajerosStyles.texto,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // TABLA CONTENEDORA OSCURA
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: ConsultarPasajerosStyles.tarjeta,
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    headingRowHeight: 54,
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFF1A1238),
                    ),
                    headingTextStyle: const TextStyle(
                      color: ConsultarPasajerosStyles.secundario,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      letterSpacing: 0.5,
                    ),
                    dataRowMinHeight: 56,
                    dataRowMaxHeight: 66,
                    columnSpacing: 42,
                    dividerThickness: 0.8,
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('NOMBRE COMPLETO')),
                      DataColumn(label: Text('CELULAR')),
                      DataColumn(label: Text('CARNET DE IDENTIDAD')),
                    ],
                    rows: List.generate(controller.pasajeros.length, (index) {
                      final pasajero = controller.pasajeros[index];
                      final esPar = index % 2 == 0;

                      return DataRow(
                        color: WidgetStateProperty.all(
                          esPar
                              ? ConsultarPasajerosStyles.superficie
                              : ConsultarPasajerosStyles.filaAlterna,
                        ),
                        cells: [
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: ConsultarPasajerosStyles.principal
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '#${pasajero['id_pasajero'] ?? pasajero['id'] ?? '-'}',
                                style: const TextStyle(
                                  color: ConsultarPasajerosStyles.secundario,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${pasajero['nombre'] ?? 'Sin nombre'}',
                              style: ConsultarPasajerosStyles.nombre,
                            ),
                          ),
                          DataCell(
                            Text(
                              '${pasajero['numero_celular'] ?? pasajero['celular'] ?? '-'}',
                              style: const TextStyle(
                                color: ConsultarPasajerosStyles.textoSecundario,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${pasajero['carnet_identidad'] ?? pasajero['ci'] ?? '-'}',
                              style: const TextStyle(
                                color: ConsultarPasajerosStyles.texto,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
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