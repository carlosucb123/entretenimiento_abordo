import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class StylesJuegos {
  // BANNER DESTACADO (SUBWAY SURFERS)
  static BoxDecoration bannerDestacado = BoxDecoration(
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: EstilosColores.primario.withValues(alpha: 0.55),
      width: 1.5,
    ),
    gradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        EstilosColores.primario.withValues(alpha: 0.22),
        EstilosColores.fondoSecundario,
        EstilosColores.secundario.withValues(alpha: 0.25),
      ],
    ),
  );

  // ETIQUETA SUPERIOR DEL BANNER ("MÁS JUGADO A BORDO · 28 MB")
  static BoxDecoration insigniaDestacado = BoxDecoration(
    color: EstilosColores.primario.withValues(alpha: 0.22),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: EstilosColores.primario.withValues(alpha: 0.45),
    ),
  );

  // TARJETA DE JUEGO
  static BoxDecoration tarjetaJuego = BoxDecoration(
    color: EstilosColores.fondoSecundario,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: EstilosColores.bordes),
  );

  // DEGRADADO INFERIOR DE LA IMAGEN DEL JUEGO
  static BoxDecoration degradadoTarjeta = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.45, 0.72, 1.0],
      colors: [
        Colors.transparent,
        EstilosColores.fondoSecundario.withValues(alpha: 0.92),
        EstilosColores.fondoSecundario,
      ],
    ),
  );

  // PÍLDORA DE CATEGORÍA
  static BoxDecoration pildoraCategoria(bool seleccionada) {
    return BoxDecoration(
      color: seleccionada
          ? EstilosColores.textoBlanco
          : EstilosColores.fondoCampo,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: seleccionada
            ? EstilosColores.textoBlanco
            : EstilosColores.bordes,
      ),
    );
  }

  // BOTÓN CIRCULAR DE PLAY EN TARJETAS
  static BoxDecoration botonPlayCircular = BoxDecoration(
    color: EstilosColores.primario.withValues(alpha: 0.22),
    shape: BoxShape.circle,
  );

  // ESTILOS DE TEXTO ESPECÍFICOS
  static TextStyle textoInsignia = EstiloColoresLetras.normal.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.8,
    color: EstilosColores.primario,
  );

  static TextStyle textoEtiquetaJuego = EstiloColoresLetras.normal.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.7,
    color: EstilosColores.primario,
  );

  static TextStyle textoTituloJuego = EstiloColoresLetras.subtitulo.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.bold,
  );
}

// WIDGET: PÍLDORA DE FILTRO DE JUEGOS
class PildoraFiltroJuego extends StatelessWidget {
  final String texto;
  final bool seleccionada;
  final VoidCallback alPresionar;

  const PildoraFiltroJuego({
    super.key,
    required this.texto,
    required this.seleccionada,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alPresionar,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: StylesJuegos.pildoraCategoria(seleccionada),
        child: Text(
          texto,
          style: EstiloColoresLetras.normal.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: seleccionada
                ? EstilosColores.fondo
                : EstilosColores.textoBlanco,
          ),
        ),
      ),
    );
  }
}

// WIDGET: BANNER DEL JUEGO DESTACADO
class BannerJuegoDestacado extends StatelessWidget {
  final String insignia;
  final String titulo;
  final String descripcion;
  final String detallesTecnicos;
  final String imagenCircular;
  final VoidCallback alJugar;

  const BannerJuegoDestacado({
    super.key,
    required this.insignia,
    required this.titulo,
    required this.descripcion,
    required this.detallesTecnicos,
    required this.imagenCircular,
    required this.alJugar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      decoration: StylesJuegos.bannerDestacado,
      child: Row(
        children: [
          // INFORMACIÓN IZQUIERDA
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: StylesJuegos.insigniaDestacado,
                  child: Text(
                    insignia.toUpperCase(),
                    style: StylesJuegos.textoInsignia,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  titulo,
                  style: EstiloColoresLetras.titulo.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  descripcion,
                  style: EstiloColoresLetras.descripcion.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 18),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: alJugar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: EstilosColores.primario,
                        foregroundColor: EstilosColores.textoBlanco,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(
                        'Jugar Ahora',
                        style: EstiloColoresLetras.normal.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      detallesTecnicos,
                      style: EstiloColoresLetras.descripcion.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),

          // IMAGEN CIRCULAR DERECHA
          Container(
            width: 125,
            height: 125,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: EstilosColores.primario.withValues(alpha: 0.4),
                width: 2.5,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                imagenCircular,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: EstilosColores.fondoCampo,
                    child: const Icon(
                      Icons.sports_esports_rounded,
                      size: 50,
                      color: EstilosColores.primario,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// WIDGET: TARJETA INDIVIDUAL DE JUEGO
class TarjetaJuego extends StatelessWidget {
  final String titulo;
  final String subcategoria;
  final String descripcionCorta;
  final String imagen;
  final VoidCallback alPresionar;

  const TarjetaJuego({
    super.key,
    required this.titulo,
    required this.subcategoria,
    required this.descripcionCorta,
    required this.imagen,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: StylesJuegos.tarjetaJuego,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // IMAGEN DEL JUEGO
          Image.asset(
            imagen,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: EstilosColores.fondoCampo,
                child: const Center(
                  child: Icon(
                    Icons.videogame_asset_outlined,
                    size: 52,
                    color: EstilosColores.textoGris,
                  ),
                ),
              );
            },
          ),

          // DEGRADADO INFERIOR
          Container(decoration: StylesJuegos.degradadoTarjeta),

          // TEXTOS Y BOTÓN PLAY
          Positioned(
            left: 18,
            right: 18,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  subcategoria.toUpperCase(),
                  style: StylesJuegos.textoEtiquetaJuego,
                ),
                const SizedBox(height: 6),
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StylesJuegos.textoTituloJuego,
                ),
                const SizedBox(height: 14),
                Divider(
                  color: EstilosColores.bordes.withValues(alpha: 0.7),
                  height: 1,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        descripcionCorta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EstiloColoresLetras.descripcion.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: alPresionar,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: StylesJuegos.botonPlayCircular,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: EstilosColores.primario,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}