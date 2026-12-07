import 'package:flutter/material.dart';

import 'catalogo_peliculas_controller.dart';
import 'catalogo_peliculas_styles.dart';

class CatalogoPeliculasTabla extends StatefulWidget {
  final CatalogoPeliculasController controller;
  final void Function(Map<String, dynamic>) onEditar;
  final void Function(int) onEliminar;

  const CatalogoPeliculasTabla({
    super.key,
    required this.controller,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  State<CatalogoPeliculasTabla> createState() =>
      _CatalogoPeliculasTablaState();
}

class _CatalogoPeliculasTablaState extends State<CatalogoPeliculasTabla> {
  final ScrollController _scrollVerticalController = ScrollController();
  final ScrollController _scrollHorizontalController = ScrollController();

  static const String servidorMultimedia = 'http://192.168.184.11:8080';

  @override
  void dispose() {
    _scrollVerticalController.dispose();
    _scrollHorizontalController.dispose();
    super.dispose();
  }

  String construirUrl(String? ruta) {
    if (ruta == null || ruta.isEmpty) return '';
    if (ruta.startsWith('http')) return ruta;

    return '$servidorMultimedia${ruta.startsWith('/') ? '' : '/'}$ruta';
  }

  Widget _construirPortada(String? ruta) {
    final url = construirUrl(ruta);

    if (url.isEmpty) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: CatalogoPeliculasStyles.colorFilaAlterna,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: CatalogoPeliculasStyles.colorBorde),
        ),
        child: const Icon(
          Icons.movie_rounded,
          color: CatalogoPeliculasStyles.colorTextoSecundario,
          size: 22,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: CatalogoPeliculasStyles.colorFilaAlterna,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: CatalogoPeliculasStyles.colorBorde),
            ),
            child: const Icon(
              Icons.broken_image_outlined,
              color: CatalogoPeliculasStyles.colorTextoSecundario,
              size: 20,
            ),
          );
        },
      ),
    );
  }

  Widget _indicadorEstado(String texto, bool disponible) {
    final color = disponible
        ? CatalogoPeliculasStyles.colorExito
        : CatalogoPeliculasStyles.colorTextoSecundario;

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
            disponible ? Icons.check_circle_rounded : Icons.schedule_rounded,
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
    if (widget.controller.peliculas.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: CatalogoPeliculasStyles.tarjeta,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(35),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.movie_filter_outlined,
                  color: CatalogoPeliculasStyles.colorTextoSecundario,
                  size: 46,
                ),
                SizedBox(height: 10),
                Text(
                  'Todavía no hay películas registradas.',
                  style: TextStyle(
                    color: CatalogoPeliculasStyles.colorTextoSecundario,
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
      decoration: CatalogoPeliculasStyles.tarjeta,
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
                      headingRowHeight: 52,
                      dataRowMinHeight: 58,
                      dataRowMaxHeight: 66,
                      horizontalMargin: 18,
                      columnSpacing: 22,
                      dividerThickness: 0.7,
                      headingRowColor: WidgetStateProperty.all(
                        const Color(0xFF1A1238),
                      ),
                      headingTextStyle: const TextStyle(
                        color: CatalogoPeliculasStyles.colorSecundario,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        letterSpacing: 0.4,
                      ),
                      dataTextStyle: const TextStyle(
                        color: CatalogoPeliculasStyles.colorTexto,
                      ),
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('PORTADA')),
                        DataColumn(label: Text('TÍTULO')),
                        DataColumn(label: Text('CATEGORÍA')),
                        DataColumn(label: Text('DESCRIPCIÓN')),
                        DataColumn(label: Text('TRÁILER')),
                        DataColumn(label: Text('ACCIONES')),
                      ],
                      rows: List.generate(
                        widget.controller.peliculas.length,
                        (index) {
                          final pelicula = widget.controller.peliculas[index];
                          final esPar = index % 2 == 0;
                          final id = int.tryParse(
                                pelicula['id_pelicula']?.toString() ?? '',
                              ) ??
                              0;
                          final portada = pelicula['portada']?.toString();
                          final trailer =
                              pelicula['url_trailer']?.toString() ?? '';
                          final descripcion =
                              pelicula['descripcion']?.toString().trim() ?? '';

                          return DataRow(
                            color: WidgetStateProperty.all(
                              esPar
                                  ? CatalogoPeliculasStyles.colorSuperficie
                                  : CatalogoPeliculasStyles.colorFilaAlterna,
                            ),
                            cells: [
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CatalogoPeliculasStyles
                                        .colorPrincipal
                                        .withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    '#$id',
                                    style: const TextStyle(
                                      color: CatalogoPeliculasStyles
                                          .colorSecundario,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(_construirPortada(portada)),
                              DataCell(
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 185),
                                  child: Text(
                                    pelicula['titulo']?.toString() ?? '',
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
                                  pelicula['categoria']?.toString() ?? '',
                                  style: const TextStyle(
                                    color: CatalogoPeliculasStyles
                                        .colorTextoSecundario,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              DataCell(
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 210),
                                  child: Text(
                                    descripcion.isEmpty ? '—' : descripcion,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: CatalogoPeliculasStyles
                                          .colorTextoSecundario,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                _indicadorEstado(
                                  trailer.trim().isEmpty
                                      ? 'Sin tráiler'
                                      : 'Disponible',
                                  trailer.trim().isNotEmpty,
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: CatalogoPeliculasStyles
                                            .colorSecundario
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: IconButton(
                                        tooltip: 'Editar película',
                                        icon: const Icon(
                                          Icons.edit_rounded,
                                          size: 19,
                                          color: CatalogoPeliculasStyles
                                              .colorSecundario,
                                        ),
                                        onPressed: () =>
                                            widget.onEditar(pelicula),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: CatalogoPeliculasStyles
                                            .colorPeligro
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: IconButton(
                                        tooltip: 'Desactivar película',
                                        icon: const Icon(
                                          Icons.block_rounded,
                                          size: 19,
                                          color: CatalogoPeliculasStyles
                                              .colorPeligro,
                                        ),
                                        onPressed: id == 0
                                            ? null
                                            : () => widget.onEliminar(id),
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