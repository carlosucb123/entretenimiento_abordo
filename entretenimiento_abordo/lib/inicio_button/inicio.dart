import 'package:entretenimiento_abordo/inicio_button/inicio_styles.dart';
import 'package:flutter/material.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilos_colores.dart';
import 'package:entretenimiento_abordo/estilos_importante/estilo_colores_letras.dart';

class InicioServicio extends StatelessWidget {
  final VoidCallback? onIrPeliculas;
  final VoidCallback? onIrMusica;
  final VoidCallback? onIrJuegos;

  const InicioServicio({
    super.key,
    this.onIrPeliculas,
    this.onIrMusica,
    this.onIrJuegos,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: EstilosColores.fondo,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. BANNER DE BIENVENIDA Y VERSIÓN DEL SISTEMA
            _buildBannerPrincipal(),
            const SizedBox(height: 32),

            // 2. ACTUALIZACIONES DEL CATÁLOGO (AÑO DE ACTUALIZACIÓN)
            Text(
              'Actualizaciones del Catálogo Multimedia',
              style: EstiloColoresLetras.titulo.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 6),
            Text(
              'Contenido sincronizado offline y actualizado para tu viaje',
              style: EstiloColoresLetras.descripcion,
            ),
            const SizedBox(height: 18),
            _buildSeccionActualizaciones(),
            const SizedBox(height: 36),

            // 3. CURIOSIDADES, ZONAS TURÍSTICAS Y RESTAURANTES
            Text(
              'Guía de Ruta: Turismo, Gastronomía y Curiosidades',
              style: EstiloColoresLetras.titulo.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 6),
            Text(
              'Lugares imperdibles, sabores locales y datos curiosos de la región',
              style: EstiloColoresLetras.descripcion,
            ),
            const SizedBox(height: 18),
            _buildSeccionTurismo(),
            const SizedBox(height: 36),

            // 4. QUÉ HACER EN CASO DE EMERGENCIA O IMPREVISTOS
            Text(
              'Seguridad y Asistencia a Bordo',
              style: EstiloColoresLetras.titulo.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 6),
            Text(
              'Indicaciones importantes sobre qué hacer en caso de alguna eventualidad',
              style: EstiloColoresLetras.descripcion,
            ),
            const SizedBox(height: 18),
            _buildSeccionEmergencias(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerPrincipal() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: InicioStyles.bannerHero,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: InicioStyles.insigniaMorada,
                  child: Text(
                    'PORTAL ACTUALIZADO · EDICIÓN 2026',
                    style: EstiloColoresLetras.normal.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: EstilosColores.primario,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Bienvenido a Entretenimiento a Bordo',
                  style: EstiloColoresLetras.titulo.copyWith(fontSize: 26),
                ),
                const SizedBox(height: 8),
                Text(
                  'Disfruta de estrenos de cine, listas musicales sin conexión, videojuegos instantáneos y recomendaciones de tu destino sin consumir tus datos móviles.',
                  style: EstiloColoresLetras.descripcion.copyWith(
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Image.asset(
            'images_entretenimiento_abordo/logo.png',
            height: 75,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.directions_bus_filled_rounded,
              size: 64,
              color: EstilosColores.primario,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeccionActualizaciones() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool esPantallaPequena = constraints.maxWidth < 800;
        final tarjetas = [
          TarjetaActualizacion(
            icono: Icons.movie_filter_rounded,
            titulo: 'Películas y Estrenos',
            anioActualizacion: 'Actualizado 2026',
            detalle: 'Catálogo Full HD con estrenos recientes, ciencia ficción, drama y acción.',
            alPresionar: onIrPeliculas ?? () {},
          ),
          TarjetaActualizacion(
            icono: Icons.album_rounded,
            titulo: 'Música y Playlists',
            anioActualizacion: 'Actualizado 2026',
            detalle: 'Éxitos del año, rock clásico, electrónica y sonidos andinos para el viaje.',
            alPresionar: onIrMusica ?? () {},
          ),
          TarjetaActualizacion(
            icono: Icons.sports_esports_rounded,
            titulo: 'Juegos WebGL',
            anioActualizacion: 'Versión 2026',
            detalle: 'Juegos táctiles ligeros que corren directo en el navegador sin descargas.',
            alPresionar: onIrJuegos ?? () {},
          ),
        ];

        if (esPantallaPequena) {
          return Column(
            children: tarjetas
                .map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: t,
                    ))
                .toList(),
          );
        }

        return Row(
          children: [
            Expanded(child: tarjetas[0]),
            const SizedBox(width: 20),
            Expanded(child: tarjetas[1]),
            const SizedBox(width: 20),
            Expanded(child: tarjetas[2]),
          ],
        );
      },
    );
  }

  Widget _buildSeccionTurismo() {
    return LayoutBuilder(
      builder: (context, constraints) {
        int columnas = 3;
        if (constraints.maxWidth < 700) {
          columnas = 1;
        } else if (constraints.maxWidth < 1050) {
          columnas = 2;
        }

        final lugares = [
          const TarjetaGuiaLocal(
            categoria: 'Zona Turística',
            titulo: 'Valle de la Luna y Miradores',
            descripcion:
                'Formaciones geológicas únicas esculpidas por la erosión a pocos minutos del centro urbano, ideales para recorridos fotográficos.',
            datoCurioso:
                'Dato curioso: Neil Armstrong visitó este lugar y comentó que le recordaba al paisaje lunar.',
            imagen: 'images_entretenimiento_abordo/turismo_valle.jpg',
          ),
          const TarjetaGuiaLocal(
            categoria: 'Restaurante Recomendado',
            titulo: 'Gastronomía Tradicional de Altura',
            descripcion:
                'Prueba platos típicos como el fricasé, chairo paceño, salteñas por la mañana y api con pastel en mercados y restaurantes tradicionales.',
            datoCurioso:
                'Dato curioso: A más de 3.600 m s. n. m., el agua hierve alrededor de los 88 °C, lo que cambia los tiempos de cocción.',
            imagen: 'images_entretenimiento_abordo/restaurante_local.jpg',
          ),
          const TarjetaGuiaLocal(
            categoria: 'Curiosidad de la Zona',
            titulo: 'Teleféricos y Arquitectura Andina',
            descripcion:
                'La red de transporte por cable más extensa del mundo conecta distintos puntos de la ciudad ofreciendo vistas panorámicas de la cordillera.',
            datoCurioso:
                'Dato curioso: Cada línea de teleférico lleva un color inspirado en la bandera tricolor y la wiphala.',
            imagen: 'images_entretenimiento_abordo/curiosidad_teleferico.jpg',
          ),
        ];

        if (columnas == 1) {
          return Column(
            children: lugares
                .map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: l,
                    ))
                .toList(),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(lugares.length, (index) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < lugares.length - 1 ? 20 : 0,
                ),
                child: lugares[index],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSeccionEmergencias() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool unaColumna = constraints.maxWidth < 850;
        final protocolos = [
          const TarjetaProtocolo(
            icono: Icons.health_and_safety_rounded,
            titulo: 'Emergencia Médica o Mal de Altura',
            instruccion:
                'Mantén la calma y avisa de inmediato al tripulante o conductor. La unidad cuenta con botiquín de primeros auxilios y asistencia básica.',
            esCritico: true,
          ),
          const TarjetaProtocolo(
            icono: Icons.exit_to_app_rounded,
            titulo: 'Salidas de Emergencia y Cinturón',
            instruccion:
                'Permanece con el cinturón abrochado durante todo el trayecto. Ubica las ventanas de evacuación y el martillo rompevidrios señalizados en los laterales.',
            esCritico: true,
          ),
          const TarjetaProtocolo(
            icono: Icons.wifi_tethering_error_rounded,
            titulo: 'Si el Portal se Desconecta',
            instruccion:
                'Verifica que el Wi-Fi de tu dispositivo siga conectado a la red local del bus y recarga la página. No necesitas datos móviles ni saldo.',
          ),
          const TarjetaProtocolo(
            icono: Icons.support_agent_rounded,
            titulo: 'Objetos Olvidados o Paradas',
            instruccion:
                'Antes de descender revisa tu asiento y portaequipaje. Ante cualquier inconveniente en ruta, comunícate directamente con el personal a bordo.',
          ),
        ];

        if (unaColumna) {
          return Column(
            children: protocolos
                .map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: p,
                    ))
                .toList(),
          );
        }

        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: protocolos[0]),
                const SizedBox(width: 20),
                Expanded(child: protocolos[1]),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: protocolos[2]),
                const SizedBox(width: 20),
                Expanded(child: protocolos[3]),
              ],
            ),
          ],
        );
      },
    );
  }
}