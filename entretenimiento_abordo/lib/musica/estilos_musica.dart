import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class EstilosMusica {
  // CONTENEDORES PRINCIPALES (Panel izquierdo y tabla derecha)
  static BoxDecoration panelTarjeta = BoxDecoration(
    color: EstilosColores.fondoSecundario,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: EstilosColores.bordes),
  );

  // ÍTEM DE LISTA DESTACADA (Activa / Inactiva)
  static BoxDecoration itemPlaylist(bool activa) {
    return BoxDecoration(
      color: activa ? EstilosColores.fondoCampo : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: activa ? EstilosColores.primario : Colors.transparent,
        width: 1.2,
      ),
    );
  }

  // FILA DE CANCIÓN EN LA TABLA (Sonando / Normal)
  static BoxDecoration filaCancion(bool sonando) {
    return BoxDecoration(
      color: sonando
          ? EstilosColores.primario.withOpacity(0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: sonando
            ? EstilosColores.primario.withOpacity(0.35)
            : Colors.transparent,
      ),
    );
  }

  // TEXTOS ESPECÍFICOS DE MÚSICA
  static TextStyle encabezadoTabla = EstiloColoresLetras.descripcion.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.0,
  );

  static TextStyle artistaDestacado = EstiloColoresLetras.normal.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: EstilosColores.primario,
  );
}

// WIDGET DEL DISCO GIRATORIO + ECUALIZADOR SIMULADO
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

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // DISCO DE VINILO QUE GIRA
        RotationTransition(
          turns: animacionGiro,
          child: Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
              border: Border.all(color: EstilosColores.bordes, width: 3),
              boxShadow: [
                BoxShadow(
                  color: EstilosColores.primario.withOpacity(0.22),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    imagenDisco,
                    width: 210,
                    height: 210,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF0F0F14),
                        child: const Icon(
                          Icons.album_rounded,
                          size: 110,
                          color: EstilosColores.primario,
                        ),
                      );
                    },
                  ),
                  // Agujero central del vinilo
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: EstilosColores.fondoSecundario,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: EstilosColores.bordes,
                        width: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// BARRAS DE ECUALIZADOR SIMULADAS
class EcualizadorSimulado extends StatelessWidget {
  final bool activo;

  const EcualizadorSimulado({super.key, required this.activo});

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

// BOTÓN MORADO "REPRODUCIR LISTA" / "PAUSAR LISTA"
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
      icon: Icon(
        reproduciendo ? Icons.pause_rounded : Icons.play_arrow_rounded,
        size: 20,
      ),
      label: Text(
        reproduciendo ? 'Pausar Lista' : 'Reproducir Lista',
        style: EstiloColoresLetras.normal.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}