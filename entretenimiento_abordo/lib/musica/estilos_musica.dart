
import 'package:flutter/material.dart';

import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class EstilosMusica {
  static BoxDecoration panelTarjeta = BoxDecoration(
    color: EstilosColores.fondoSecundario,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: EstilosColores.bordes,
    ),
  );

  static BoxDecoration itemPlaylist(bool activa) {
    return BoxDecoration(
      color: activa
          ? EstilosColores.fondoCampo
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: activa
            ? EstilosColores.primario
            : Colors.transparent,
        width: 1.2,
      ),
    );
  }

  static BoxDecoration filaCancion(bool sonando) {
    return BoxDecoration(
      color: sonando
          ? EstilosColores.primario.withValues(alpha: 0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: sonando
            ? EstilosColores.primario.withValues(alpha: 0.35)
            : Colors.transparent,
      ),
    );
  }

  static TextStyle encabezadoTabla =
      EstiloColoresLetras.descripcion.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.0,
  );

  static TextStyle artistaDestacado =
      EstiloColoresLetras.normal.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: EstilosColores.primario,
  );
}

// ======================================================
// DISCO GIRATORIO CON PORTADA DINÁMICA
// ======================================================

class DiscoGiratorio extends StatelessWidget {
  final Animation<double> animacionGiro;
  final String imagenDisco;
  final bool reproduciendo;

  const DiscoGiratorio({
    super.key,
    required this.animacionGiro,
    required this.imagenDisco,
    required this.reproduciendo,
  });

  static const double tamanoDisco = 210;

  Widget _portadaPredeterminada() {
    return Container(
      width: tamanoDisco,
      height: tamanoDisco,
      color: const Color(0xFF11111A),
      child: const Center(
        child: Icon(
          Icons.album_rounded,
          size: 105,
          color: EstilosColores.primario,
        ),
      ),
    );
  }

  Widget _construirPortada() {
    final url = imagenDisco.trim();

    if (url.isEmpty) {
      debugPrint('DISCO: La canción no tiene URL de portada.');
      return _portadaPredeterminada();
    }

    if (url.startsWith('http://') ||
        url.startsWith('https://')) {
      debugPrint('DISCO: Cargando portada: $url');

      return Image.network(
        url,
        width: tamanoDisco,
        height: tamanoDisco,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
        loadingBuilder: (context, child, progress) {
          if (progress == null) {
            debugPrint('DISCO: Portada cargada correctamente.');
            return child;
          }

          return Container(
            width: tamanoDisco,
            height: tamanoDisco,
            color: const Color(0xFF11111A),
            child: const Center(
              child: CircularProgressIndicator(
                color: EstilosColores.primario,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('DISCO: ERROR AL CARGAR PORTADA');
          debugPrint('URL: $url');
          debugPrint('ERROR: $error');

          return _portadaPredeterminada();
        },
      );
    }

    debugPrint('DISCO: Ruta de imagen local: $url');

    return Image.asset(
      url,
      width: tamanoDisco,
      height: tamanoDisco,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('DISCO: ERROR AL CARGAR ASSET: $error');
        return _portadaPredeterminada();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animacionGiro,
      builder: (context, child) {
        return Transform.rotate(
          angle: animacionGiro.value * 6.283185307179586,
          child: child,
        );
      },
      child: Container(
        width: tamanoDisco,
        height: tamanoDisco,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF09090F),
          border: Border.all(
            color: EstilosColores.bordes,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: EstilosColores.primario.withValues(alpha: 0.25),
              blurRadius: 25,
              spreadRadius: 3,
            ),
          ],
        ),
        child: ClipOval(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // PORTADA REAL DE CADA CANCIÓN.
              Positioned.fill(
                child: _construirPortada(),
              ),

              // ANILLOS DEL VINILO.
              IgnorePointer(
                child: Container(
                  width: 125,
                  height: 125,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              IgnorePointer(
                child: Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                      width: 1,
                    ),
                  ),
                ),
              ),

              // CENTRO DEL DISCO.
              IgnorePointer(
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF11111A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: EstilosColores.primario,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: CircleAvatar(
                      radius: 3,
                      backgroundColor: Colors.white,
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
}

// ======================================================
// ECUALIZADOR
// ======================================================

class EcualizadorSimulado extends StatelessWidget {
  final bool activo;

  const EcualizadorSimulado({
    super.key,
    required this.activo,
  });

  @override
  Widget build(BuildContext context) {
    final alturas = activo
        ? [10.0, 20.0, 14.0, 22.0, 12.0]
        : [6.0, 6.0, 6.0, 6.0, 6.0];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(alturas.length, (index) {
        final esMorada = index % 2 == 1;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          width: 3.5,
          height: alturas[index],
          decoration: BoxDecoration(
            color: esMorada
                ? EstilosColores.primario
                : EstilosColores.textoBlanco,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

// ======================================================
// BOTÓN REPRODUCIR LISTA
// ======================================================

class BotonReproducirLista extends StatelessWidget {
  final bool reproduciendo;
  final VoidCallback alPresionar;

  const BotonReproducirLista({
    super.key,
    required this.reproduciendo,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: alPresionar,
      style: ElevatedButton.styleFrom(
        backgroundColor: EstilosColores.primario,
        foregroundColor: EstilosColores.textoBlanco,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
      icon: Icon(
        reproduciendo
            ? Icons.pause_rounded
            : Icons.play_arrow_rounded,
        size: 20,
      ),
      label: Text(
        reproduciendo
            ? 'Pausar Lista'
            : 'Reproducir Lista',
        style: EstiloColoresLetras.normal.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
