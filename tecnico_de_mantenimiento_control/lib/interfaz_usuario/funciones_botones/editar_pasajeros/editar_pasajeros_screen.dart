import 'package:flutter/material.dart';
import 'editar_pasajeros_controller.dart';
import 'editar_pasajeros_styles.dart';

class EditarPasajerosScreen extends StatefulWidget {
  const EditarPasajerosScreen({super.key});

  @override
  State<EditarPasajerosScreen> createState() =>
      _EditarPasajerosScreenState();
}

class _EditarPasajerosScreenState
    extends State<EditarPasajerosScreen> {
  final controller = EditarPasajerosController();

  List<dynamic> pasajeros = [];
  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarPasajeros();
  }

  Future<void> cargarPasajeros() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final resultado = await controller.consultarPasajeros();

      if (!mounted) return;

      setState(() {
        pasajeros = resultado;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  Future<void> abrirEdicion(Map<String, dynamic> pasajero) async {
    final nombreController =
        TextEditingController(text: pasajero['nombre']?.toString() ?? '');

    final carnetController = TextEditingController(
      text: pasajero['carnet_identidad']?.toString() ?? '',
    );

    final celularController = TextEditingController(
      text: pasajero['numero_celular']?.toString() ?? '',
    );

    final formularioKey = GlobalKey<FormState>();

    final guardar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: EditarPasajerosStyles.superficie,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: EditarPasajerosStyles.principal.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      EditarPasajerosStyles.principal,
                      EditarPasajerosStyles.secundario,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Editar pasajero',
                style: TextStyle(
                  color: EditarPasajerosStyles.texto,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Form(
            key: formularioKey,
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nombreController,
                    style: const TextStyle(color: EditarPasajerosStyles.texto),
                    decoration: EditarPasajerosStyles.campoDialogo(
                      label: 'Nombre completo',
                      icon: Icons.person_outline_rounded,
                    ),
                    validator: (valor) =>
                        valor == null || valor.trim().length < 2
                            ? 'Ingrese un nombre válido'
                            : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: celularController,
                    style: const TextStyle(color: EditarPasajerosStyles.texto),
                    keyboardType: TextInputType.phone,
                    decoration: EditarPasajerosStyles.campoDialogo(
                      label: 'Número de celular',
                      icon: Icons.phone_android_outlined,
                    ),
                    validator: (valor) =>
                        valor == null || valor.trim().length < 7
                            ? 'Ingrese un celular válido'
                            : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: carnetController,
                    style: const TextStyle(color: EditarPasajerosStyles.texto),
                    decoration: EditarPasajerosStyles.campoDialogo(
                      label: 'Carnet de identidad',
                      icon: Icons.badge_outlined,
                    ),
                    validator: (valor) =>
                        valor == null || valor.trim().length < 3
                            ? 'Ingrese un carnet válido'
                            : null,
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: TextButton.styleFrom(
                foregroundColor: EditarPasajerosStyles.textoSecundario,
              ),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: EditarPasajerosStyles.principal,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              onPressed: () {
                if (formularioKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text(
                'Guardar cambios',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (guardar == true) {
      try {
        await controller.editarPasajero(
          id: int.parse(pasajero['id_pasajero'].toString()),
          nombre: nombreController.text,
          carnet: carnetController.text,
          celular: celularController.text,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: const Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: 10),
                Text('Pasajero actualizado correctamente'),
              ],
            ),
            backgroundColor: const Color(0xFF059669),
          ),
        );

        await cargarPasajeros();
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: EditarPasajerosStyles.peligro,
          ),
        );
      }
    }

    nombreController.dispose();
    carnetController.dispose();
    celularController.dispose();
  }

  Future<void> confirmarEliminacion(
      Map<String, dynamic> pasajero) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: EditarPasajerosStyles.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: EditarPasajerosStyles.peligro.withValues(alpha: 0.45),
            width: 1.2,
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: EditarPasajerosStyles.peligro.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: EditarPasajerosStyles.peligro,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Desactivar pasajero',
              style: TextStyle(
                color: EditarPasajerosStyles.texto,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Text(
          '¿Deseas desactivar a ${pasajero['nombre']}? '
          'Ya no aparecerá en la lista de pasajeros activos.',
          style: const TextStyle(
            color: EditarPasajerosStyles.textoSecundario,
            height: 1.45,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(
              foregroundColor: EditarPasajerosStyles.textoSecundario,
            ),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: EditarPasajerosStyles.peligro,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text(
              'Desactivar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await controller.eliminarPasajero(
          int.parse(pasajero['id_pasajero'].toString()),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: const Row(
              children: [
                Icon(Icons.check_circle_outline, color: Colors.white),
                SizedBox(width: 10),
                Text('Pasajero desactivado correctamente'),
              ],
            ),
            backgroundColor: const Color(0xFF059669),
          ),
        );

        await cargarPasajeros();
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: EditarPasajerosStyles.peligro,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EditarPasajerosStyles.fondo,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0A0D18),
        foregroundColor: EditarPasajerosStyles.texto,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: EditarPasajerosStyles.borde,
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: EditarPasajerosStyles.principal.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: EditarPasajerosStyles.principal.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.edit_note_rounded,
                size: 19,
                color: EditarPasajerosStyles.secundario,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Editar pasajeros',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: EditarPasajerosStyles.texto,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: cargando ? null : cargarPasajeros,
              icon: const Icon(
                Icons.refresh_rounded,
                color: EditarPasajerosStyles.secundario,
              ),
              tooltip: 'Actualizar',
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
              EditarPasajerosStyles.fondo,
            ],
          ),
        ),
        child: _construirContenido(),
      ),
    );
  }

  Widget _construirContenido() {
    if (cargando) {
      return const Center(
        child: CircularProgressIndicator(
          color: EditarPasajerosStyles.secundario,
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: EditarPasajerosStyles.tarjeta,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: EditarPasajerosStyles.peligro,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: EditarPasajerosStyles.texto,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: EditarPasajerosStyles.principal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: cargarPasajeros,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (pasajeros.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: EditarPasajerosStyles.tarjeta,
          child: const Text(
            'No hay pasajeros registrados.',
            style: TextStyle(
              color: EditarPasajerosStyles.textoSecundario,
              fontSize: 15,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Administración de pasajeros',
                    style: EditarPasajerosStyles.titulo,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Modifica datos de contacto o desactiva accesos a bordo',
                    style: EditarPasajerosStyles.detalle,
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color:
                      EditarPasajerosStyles.secundario.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        EditarPasajerosStyles.secundario.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  'Total: ${pasajeros.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: EditarPasajerosStyles.texto,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: EditarPasajerosStyles.tarjeta,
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
                    headingTextStyle: EditarPasajerosStyles.encabezado,
                    dataRowMinHeight: 56,
                    dataRowMaxHeight: 66,
                    columnSpacing: 36,
                    dividerThickness: 0.8,
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('NOMBRE')),
                      DataColumn(label: Text('CELULAR')),
                      DataColumn(label: Text('CARNET')),
                      DataColumn(label: Text('ACCIONES')),
                    ],
                    rows: List.generate(pasajeros.length, (index) {
                      final pasajero =
                          Map<String, dynamic>.from(pasajeros[index]);
                      final esPar = index % 2 == 0;

                      return DataRow(
                        color: WidgetStateProperty.all(
                          esPar
                              ? EditarPasajerosStyles.superficie
                              : EditarPasajerosStyles.filaAlterna,
                        ),
                        cells: [
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: EditarPasajerosStyles.principal
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '#${pasajero['id_pasajero'] ?? '-'}',
                                style: const TextStyle(
                                  color: EditarPasajerosStyles.secundario,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${pasajero['nombre'] ?? '-'}',
                              style: const TextStyle(
                                color: EditarPasajerosStyles.texto,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${pasajero['numero_celular'] ?? '-'}',
                              style: const TextStyle(
                                color: EditarPasajerosStyles.textoSecundario,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${pasajero['carnet_identidad'] ?? '-'}',
                              style: const TextStyle(
                                color: EditarPasajerosStyles.texto,
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: EditarPasajerosStyles.secundario
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: IconButton(
                                    tooltip: 'Editar pasajero',
                                    onPressed: () => abrirEdicion(pasajero),
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      size: 19,
                                      color: EditarPasajerosStyles.secundario,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: EditarPasajerosStyles.peligro
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: IconButton(
                                    tooltip: 'Desactivar pasajero',
                                    onPressed: () =>
                                        confirmarEliminacion(pasajero),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 19,
                                      color: EditarPasajerosStyles.peligro,
                                    ),
                                  ),
                                ),
                              ],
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