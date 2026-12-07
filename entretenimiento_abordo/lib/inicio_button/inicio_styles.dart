import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class InicioStyles {
  // BANNER PRINCIPAL DE BIENVENIDA
  static BoxDecoration bannerHero = BoxDecoration(
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: EstilosColores.primario.withValues(alpha: 0.45),
      width: 1.5,
    ),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        EstilosColores.primario.withValues(alpha: 0.25),
        EstilosColores.fondoSecundario,
        EstilosColores.fondoCampo,
      ],
    ),
  );

  // TARJETA ESTÁNDAR (Actualizaciones y Emergencias)
  static BoxDecoration tarjetaBase = BoxDecoration(
    color: EstilosColores.fondoSecundario,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: EstilosColores.bordes),
  );

  // TARJETA DE EMERGENCIA CON BORDE DE ALERTA SUTIL
  static BoxDecoration tarjetaEmergencia = BoxDecoration(
    color: EstilosColores.fondoSecundario,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: EstilosColores.error.withValues(alpha: 0.45),
      width: 1.2,
    ),
  );

  // ETIQUETA / INSIGNIA MORADA
  static BoxDecoration insigniaMorada = BoxDecoration(
    color: EstilosColores.primario.withValues(alpha: 0.2),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: EstilosColores.primario.withValues(alpha: 0.4),
    ),
  );

  // DEGRADADO INFERIOR PARA TARJETAS CON IMAGEN
  static BoxDecoration degradadoImagen = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.3, 0.7, 1.0],
      colors: [
        Colors.transparent,
        EstilosColores.fondoSecundario.withValues(alpha: 0.9),
        EstilosColores.fondoSecundario,
      ],
    ),
  );
}

// WIDGET 1: TARJETA DE ACTUALIZACIÓN DE CATÁLOGO (PELÍCULAS, MÚSICA, JUEGOS)
class TarjetaActualizacion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String anioActualizacion;
  final String detalle;
  final VoidCallback alPresionar;

  const TarjetaActualizacion({
    super.key,
    required this.icono,
    required this.titulo,
    required this.anioActualizacion,
    required this.detalle,
    required this.alPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alPresionar,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: InicioStyles.tarjetaBase,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: EstilosColores.primario.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icono,
                    color: EstilosColores.primario,
                    size: 24,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: InicioStyles.insigniaMorada,
                  child: Text(
                    anioActualizacion,
                    style: EstiloColoresLetras.normal.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: EstilosColores.primario,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: EstiloColoresLetras.subtitulo.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 6),
            Text(
              detalle,
              style: EstiloColoresLetras.descripcion.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'Explorar sección',
                  style: EstiloColoresLetras.normal.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: EstilosColores.primario,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: EstilosColores.primario,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// WIDGET 2: TARJETA CON IMAGEN PARA TURISMO, RESTAURANTES Y CURIOSIDADES
class TarjetaGuiaLocal extends StatelessWidget {
  final String categoria;
  final String titulo;
  final String descripcion;
  final String datoCurioso;
  final String imagen;

  const TarjetaGuiaLocal({
    super.key,
    required this.categoria,
    required this.titulo,
    required this.descripcion,
    required this.datoCurioso,
    required this.imagen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: InicioStyles.tarjetaBase,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGEN SUPERIOR CON ETIQUETA
          SizedBox(
            height: 165,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  imagen,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: EstilosColores.fondoCampo,
                      child: const Center(
                        child: Icon(
                          Icons.landscape_rounded,
                          size: 46,
                          color: EstilosColores.textoGris,
                        ),
                      ),
                    );
                  },
                ),
                Container(decoration: InicioStyles.degradadoImagen),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: EstilosColores.primario.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      categoria.toUpperCase(),
                      style: EstiloColoresLetras.normal.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: EstilosColores.primario,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // CONTENIDO TEXTUAL
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: EstiloColoresLetras.subtitulo.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  descripcion,
                  style: EstiloColoresLetras.descripcion.copyWith(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: EstilosColores.fondoCampo,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: EstilosColores.primario,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          datoCurioso,
                          style: EstiloColoresLetras.normal.copyWith(
                            fontSize: 12,
                            color: EstilosColores.textoGris,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// WIDGET 3: TARJETA DE PROTOCOLO / QUÉ HACER EN CASO DE EMERGENCIA
class TarjetaProtocolo extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String instruccion;
  final bool esCritico;

  const TarjetaProtocolo({
    super.key,
    required this.icono,
    required this.titulo,
    required this.instruccion,
    this.esCritico = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color colorAcento =
        esCritico ? EstilosColores.error : EstilosColores.primario;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: esCritico
          ? InicioStyles.tarjetaEmergencia
          : InicioStyles.tarjetaBase,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorAcento.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: colorAcento, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: EstiloColoresLetras.subtitulo.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  instruccion,
                  style: EstiloColoresLetras.descripcion.copyWith(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}