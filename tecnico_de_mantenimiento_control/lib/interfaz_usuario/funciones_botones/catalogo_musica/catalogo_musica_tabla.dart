import 'package:flutter/material.dart';

import 'catalogo_musica_controller.dart';
import 'catalogo_musica_styles.dart';

class CatalogoMusicaTabla extends StatefulWidget {
  final CatalogoMusicaController controller;
  final ScrollController scrollController;
  final void Function(Map<String, dynamic>) onEditar;
  final VoidCallback onActualizar;

  static const String urlImagenes = 'http://192.168.184.11:8097';

  const CatalogoMusicaTabla({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.onEditar,
    required this.onActualizar,
  });

  @override
  State<CatalogoMusicaTabla> createState() => _CatalogoMusicaTablaState();
}

class _CatalogoMusicaTablaState extends State<CatalogoMusicaTabla> {
  final ScrollController _scrollVerticalTabla = ScrollController();

  @override
  void dispose() {
    _scrollVerticalTabla.dispose();
    super.dispose();
  }

  bool _disponible(dynamic valor) => valor == true;

  String _mostrarArtistas(dynamic artistas) {
    if (artistas is List) return artistas.join(', ');
    return artistas?.toString() ?? '';
  }

  Widget _indicadorEstado({
    required bool disponible,
    required String textoDisponible,
    required String textoNoDisponible,
  }) {
    final color = disponible
        ? CatalogoMusicaStyles.colorExito
        : CatalogoMusicaStyles.colorPeligro;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            disponible
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            disponible ? textoDisponible : textoNoDisponible,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirPortada(Map<String, dynamic> musica) {
    final portada = musica['portada']?.toString() ?? '';
    final tienePortada = _disponible(musica['portada_disponible']);

    if (!tienePortada || portada.isEmpty) {
      return _portadaVacia();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        '${CatalogoMusicaTabla.urlImagenes}$portada',
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _portadaVacia(),
      ),
    );
  }

  Widget _portadaVacia() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: CatalogoMusicaStyles.colorFilaAlterna,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CatalogoMusicaStyles.colorBorde),
      ),
      child: const Icon(
        Icons.music_note_rounded,
        size: 22,
        color: CatalogoMusicaStyles.colorTextoSecundario,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller.cargando) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(35),
        decoration: CatalogoMusicaStyles.decoracionTarjeta,
        child: const Center(
          child: CircularProgressIndicator(
            color: CatalogoMusicaStyles.colorSecundario,
          ),
        ),
      );
    }

    if (widget.controller.error != null && widget.controller.musicas.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: CatalogoMusicaStyles.decoracionTarjeta,
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: CatalogoMusicaStyles.colorPeligro,
              size: 35,
            ),
            const SizedBox(height: 10),
            Text(
              widget.controller.error!,
              style: const TextStyle(
                color: CatalogoMusicaStyles.colorTexto,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: CatalogoMusicaStyles.botonPrincipal,
              onPressed: widget.onActualizar,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (widget.controller.musicas.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(35),
        decoration: CatalogoMusicaStyles.decoracionTarjeta,
        child: const Column(
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 45,
              color: CatalogoMusicaStyles.colorTextoSecundario,
            ),
            SizedBox(height: 10),
            Text(
              'No hay canciones registradas.',
              style: TextStyle(
                color: CatalogoMusicaStyles.colorTextoSecundario,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 520),
      decoration: CatalogoMusicaStyles.decoracionTarjeta,
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Scrollbar(
            controller: _scrollVerticalTabla,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _scrollVerticalTabla,
              primary: false,
              scrollDirection: Axis.vertical,
              child: Scrollbar(
                controller: widget.scrollController,
                thumbVisibility: true,
                notificationPredicate: (notification) =>
                    notification.depth == 1,
                child: SingleChildScrollView(
                  controller: widget.scrollController,
                  primary: false,
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),
                    child: DataTable(
                      columnSpacing: 18,
                      horizontalMargin: 16,
                      headingRowHeight: 52,
                      dataRowMinHeight: 56,
                      dataRowMaxHeight: 64,
                      dividerThickness: 0.7,
                      headingRowColor: WidgetStateProperty.all(
                        const Color(0xFF1A1238),
                      ),
                      headingTextStyle: const TextStyle(
                        color: CatalogoMusicaStyles.colorSecundario,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        letterSpacing: 0.4,
                      ),
                      columns: const [
                        DataColumn(label: Text('ID')),
                        DataColumn(label: Text('PORTADA')),
                        DataColumn(label: Text('CANCIÓN')),
                        DataColumn(label: Text('ARTISTAS')),
                        DataColumn(label: Text('ÁLBUM')),
                        DataColumn(label: Text('FORMATO')),
                        DataColumn(label: Text('AUDIO')),
                        DataColumn(label: Text('PORTADA EST.')),
                        DataColumn(label: Text('ACCIONES')),
                      ],
                      rows: List.generate(
                        widget.controller.musicas.length,
                        (index) {
                          final musica = widget.controller.musicas[index];
                          final esPar = index % 2 == 0;
                          final tieneMp3 =
                              _disponible(musica['mp3_disponible']);
                          final tienePortada =
                              _disponible(musica['portada_disponible']);

                          return DataRow(
                            color: WidgetStateProperty.all(
                              esPar
                                  ? CatalogoMusicaStyles.colorSuperficie
                                  : CatalogoMusicaStyles.colorFilaAlterna,
                            ),
                            cells: [
                              DataCell(
                                Text(
                                  '#${musica['id_musica'] ?? '-'}',
                                  style: const TextStyle(
                                    color: CatalogoMusicaStyles.colorSecundario,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DataCell(_construirPortada(musica)),
                              DataCell(
                                SizedBox(
                                  width: 180,
                                  child: Text(
                                    musica['nombre']?.toString() ?? '',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: CatalogoMusicaStyles.colorTexto,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 130,
                                  child: Text(
                                    _mostrarArtistas(musica['artistas']),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: CatalogoMusicaStyles
                                          .colorTextoSecundario,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 130,
                                  child: Text(
                                    musica['album']?.toString() ?? '-',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: CatalogoMusicaStyles
                                          .colorTextoSecundario,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  (musica['contenedor']?.toString() ?? 'MP3')
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    color: CatalogoMusicaStyles.colorTexto,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              DataCell(
                                _indicadorEstado(
                                  disponible: tieneMp3,
                                  textoDisponible: 'Disponible',
                                  textoNoDisponible: 'Sin audio',
                                ),
                              ),
                              DataCell(
                                _indicadorEstado(
                                  disponible: tienePortada,
                                  textoDisponible: 'Disponible',
                                  textoNoDisponible: 'Sin portada',
                                ),
                              ),
                              DataCell(
                                Container(
                                  decoration: BoxDecoration(
                                    color: CatalogoMusicaStyles.colorSecundario
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: IconButton(
                                    tooltip: 'Editar canción y portada',
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      size: 19,
                                      color:
                                          CatalogoMusicaStyles.colorSecundario,
                                    ),
                                    onPressed: () => widget.onEditar(musica),
                                  ),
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