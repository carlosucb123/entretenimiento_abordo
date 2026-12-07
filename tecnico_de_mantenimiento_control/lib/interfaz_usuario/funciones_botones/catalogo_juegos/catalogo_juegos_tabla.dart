
import 'package:flutter/material.dart';

import 'catalogo_juegos_controller.dart';
import 'catalogo_juegos_styles.dart';

class CatalogoJuegosTabla extends StatefulWidget {
  final CatalogoJuegosController controller;
  final void Function(Map<String, dynamic>) onEditar;
  final void Function(int) onEliminar;

  const CatalogoJuegosTabla({
    super.key,
    required this.controller,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  State<CatalogoJuegosTabla> createState() =>
      _CatalogoJuegosTablaState();
}

class _CatalogoJuegosTablaState extends State<CatalogoJuegosTabla> {
  final ScrollController _scrollHorizontalController =
      ScrollController();

  final ScrollController _scrollVerticalController =
      ScrollController();

  @override
  void dispose() {
    _scrollHorizontalController.dispose();
    _scrollVerticalController.dispose();
    super.dispose();
  }

  Widget construirImagen(String? direccion) {
    if (direccion == null || direccion.trim().isEmpty) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: CatalogoJuegosStyles.colorFilaAlterna,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: CatalogoJuegosStyles.colorBorde,
          ),
        ),
        child: const Icon(
          Icons.sports_esports_rounded,
          color: CatalogoJuegosStyles.colorTextoSecundario,
          size: 22,
        ),
      );
    }

    final ruta = direccion.trim();

    final urlCompleta = ruta.startsWith('http')
        ? ruta
        : '${CatalogoJuegosController.urlImagenes}$ruta';

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        urlCompleta,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: CatalogoJuegosStyles.colorFilaAlterna,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: CatalogoJuegosStyles.colorBorde,
              ),
            ),
            child: const Icon(
              Icons.broken_image_outlined,
              color: CatalogoJuegosStyles.colorTextoSecundario,
              size: 20,
            ),
          );
        },
      ),
    );
  }

  Widget estado(String texto, bool disponible) {
    final color = disponible
        ? CatalogoJuegosStyles.colorExito
        : CatalogoJuegosStyles.colorTextoSecundario;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            disponible
                ? Icons.check_circle_rounded
                : Icons.schedule_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller.juegos.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: CatalogoJuegosStyles.tarjeta,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(35),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.videogame_asset_off_outlined,
                  size: 44,
                  color: CatalogoJuegosStyles.colorTextoSecundario,
                ),
                SizedBox(height: 10),
                Text(
                  'Todavía no hay juegos registrados.',
                  style: TextStyle(
                    color: CatalogoJuegosStyles.colorTextoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: CatalogoJuegosStyles.tarjeta,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Scrollbar(
            controller: _scrollVerticalController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _scrollVerticalController,
              primary: false,
              scrollDirection: Axis.vertical,
              child: Scrollbar(
                controller: _scrollHorizontalController,
                thumbVisibility: true,
                notificationPredicate: (notification) =>
                    notification.depth == 1,
                child: SingleChildScrollView(
                  controller: _scrollHorizontalController,
                  primary: false,
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),
                    child: DataTable(
                      columnSpacing: 20,
                      horizontalMargin: 18,
                      headingRowHeight: 52,
                      dataRowMinHeight: 58,
                      dataRowMaxHeight: 66,
                      dividerThickness: 0.7,
                      headingRowColor: WidgetStateProperty.all(
                        const Color(0xFF1A1238),
                      ),
                      headingTextStyle: const TextStyle(
                        color: CatalogoJuegosStyles.colorSecundario,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        letterSpacing: 0.4,
                      ),
                      dataTextStyle: const TextStyle(
                        color: CatalogoJuegosStyles.colorTexto,
                      ),
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('PORTADA')),
                        DataColumn(label: Text('TÍTULO')),
                        DataColumn(label: Text('CATEGORÍA')),
                        DataColumn(label: Text('SUBCATEGORÍA')),
                        DataColumn(label: Text('JUEGO')),
                        DataColumn(label: Text('ACCIONES')),
                      ],
                      rows: List.generate(
                        widget.controller.juegos.length,
                        (index) {
                          final juego =
                              widget.controller.juegos[index];

                          final esPar = index % 2 == 0;

                          final id = int.tryParse(
                                juego['id_juego'].toString(),
                              ) ??
                              0;

                          final url =
                              juego['url_juego']?.toString() ?? '';

                          final imagen =
                              juego['imagen']?.toString();

                          final subcategoria =
                              juego['subcategoria']
                                      ?.toString()
                                      .trim() ??
                                  '';

                          return DataRow(
                            color: WidgetStateProperty.all(
                              esPar
                                  ? CatalogoJuegosStyles.colorSuperficie
                                  : CatalogoJuegosStyles.colorFilaAlterna,
                            ),
                            cells: [
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CatalogoJuegosStyles
                                        .colorPrincipal
                                        .withValues(alpha: 0.18),
                                    borderRadius:
                                        BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    '#$id',
                                    style: const TextStyle(
                                      color: CatalogoJuegosStyles
                                          .colorSecundario,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ),

                              DataCell(
                                construirImagen(imagen),
                              ),

                              DataCell(
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 190),
                                  child: Text(
                                    juego['titulo']?.toString() ?? '',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),

                              DataCell(
                                Text(
                                  juego['categoria_filtro']
                                          ?.toString() ??
                                      '',
                                  style: const TextStyle(
                                    color: CatalogoJuegosStyles
                                        .colorTextoSecundario,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),

                              DataCell(
                                Text(
                                  subcategoria.isEmpty
                                      ? '—'
                                      : subcategoria,
                                  style: const TextStyle(
                                    color: CatalogoJuegosStyles
                                        .colorTextoSecundario,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),

                              DataCell(
                                estado(
                                  url.trim().isEmpty
                                      ? 'Sin juego'
                                      : 'Registrado',
                                  url.trim().isNotEmpty,
                                ),
                              ),

                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: CatalogoJuegosStyles
                                            .colorSecundario
                                            .withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(9),
                                      ),
                                      child: IconButton(
                                        tooltip: 'Editar juego',
                                        icon: const Icon(
                                          Icons.edit_rounded,
                                          size: 19,
                                          color: CatalogoJuegosStyles
                                              .colorSecundario,
                                        ),
                                        onPressed: () {
                                          widget.onEditar(juego);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: CatalogoJuegosStyles
                                            .colorPeligro
                                            .withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(9),
                                      ),
                                      child: IconButton(
                                        tooltip: 'Desactivar juego',
                                        icon: const Icon(
                                          Icons.block_rounded,
                                          size: 19,
                                          color: CatalogoJuegosStyles
                                              .colorPeligro,
                                        ),
                                        onPressed: id == 0
                                            ? null
                                            : () {
                                                widget.onEliminar(id);
                                              },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
