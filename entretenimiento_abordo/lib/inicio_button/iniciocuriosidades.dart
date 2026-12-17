
import 'package:flutter/material.dart';

class InicioCuriosidades extends StatefulWidget {
  const InicioCuriosidades({super.key});

  @override
  State<InicioCuriosidades> createState() => _InicioCuriosidadesState();
}

class _InicioCuriosidadesState extends State<InicioCuriosidades> {
  int? _seccionAbierta;

  static const Color fondoTarjeta = Color(0xFF0E111D);
  static const Color morado = Color(0xFF7C3AED);
  static const Color textoPrincipal = Color(0xFFF8FAFC);
  static const Color textoSecundario = Color(0xFFADB5C5);

  final List<Map<String, dynamic>> secciones = [
    {
      'titulo': 'Gastronomía tradicional',
      'subtitulo': 'Sabores típicos de Bolivia',
      'icono': Icons.restaurant_rounded,
      'imagenes': [
        {
          'nombre': 'Api con pastel',
          'ruta': 'Imagenes Inicio/comida/apiypastel.jpeg',
        },
        {
          'nombre': 'Cuñapé',
          'ruta': 'Imagenes Inicio/comida/cu;ape.jpeg',
        },
        {
          'nombre': 'Salteña',
          'ruta': 'Imagenes Inicio/comida/salteña.jpeg',
        },
      ],
    },
    {
      'titulo': 'Curiosidades',
      'subtitulo': 'Cultura, historia y tradiciones',
      'icono': Icons.lightbulb_rounded,
      'imagenes': [
        {
          'nombre': 'Carnaval de Potosí',
          'ruta': 'Imagenes Inicio/curiosidades/canavalpotosi.jpg',
        },
        {
          'nombre': 'Iglesia de Coroico',
          'ruta': 'Imagenes Inicio/curiosidades/iglesiacoroico.jpeg',
        },
        {
          'nombre': 'Mi Teleférico',
          'ruta': 'Imagenes Inicio/curiosidades/miteleferico.jpeg',
        },
      ],
    },
    {
      'titulo': 'Lugares turísticos',
      'subtitulo': 'Descubre los paisajes de Bolivia',
      'icono': Icons.landscape_rounded,
      'imagenes': [
        {
          'nombre': 'Coroico',
          'ruta': 'Imagenes Inicio/lugares/coroico.jpeg',
        },
        {
          'nombre': 'Lago Titicaca',
          'ruta': 'Imagenes Inicio/lugares/lagotiticaca.jpeg',
        },
        {
          'nombre': 'Salar de Uyuni',
          'ruta': 'Imagenes Inicio/lugares/salar uyuni.jpeg',
        },
        {
          'nombre': 'Valle de la Luna',
          'ruta': 'Imagenes Inicio/lugares/valledelaluna.jpeg',
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Descubre Bolivia',
          style: TextStyle(
            color: textoPrincipal,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Conoce su gastronomía, cultura y lugares maravillosos.',
          style: TextStyle(
            color: textoSecundario,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),

        ...List.generate(secciones.length, (index) {
          final seccion = secciones[index];
          final bool abierta = _seccionAbierta == index;

          return Container(
            margin: const EdgeInsets.only(bottom: 13),
            decoration: BoxDecoration(
              color: fondoTarjeta,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: abierta
                    ? morado.withOpacity(0.65)
                    : Colors.white.withOpacity(0.07),
              ),
            ),
            child: Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() {
                      _seccionAbierta = abierta ? null : index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(17),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: morado.withOpacity(0.17),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            seccion['icono'] as IconData,
                            color: const Color(0xFFA78BFA),
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                seccion['titulo'] as String,
                                style: const TextStyle(
                                  color: textoPrincipal,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                seccion['subtitulo'] as String,
                                style: const TextStyle(
                                  color: textoSecundario,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          abierta
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: abierta
                              ? const Color(0xFFA78BFA)
                              : textoSecundario,
                          size: 27,
                        ),
                      ],
                    ),
                  ),
                ),

                if (abierta) ...[
                  Divider(
                    height: 1,
                    color: Colors.white.withOpacity(0.08),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(13),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final ancho = (constraints.maxWidth - 12) / 2;

                        final imagenes =
                            seccion['imagenes'] as List<Map<String, String>>;

                        return Wrap(
                          spacing: 12,
                          runSpacing: 13,
                          children: imagenes.map((imagen) {
                            return SizedBox(
                              width: ancho,
                              child: _tarjetaImagen(imagen),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _tarjetaImagen(Map<String, String> imagen) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF171C2A),
          border: Border.all(
            color: Colors.white.withOpacity(0.07),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.35,
              child: Image.asset(
                imagen['ruta']!,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF202638),
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: textoSecundario,
                        size: 32,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 12,
              ),
              child: Text(
                imagen['nombre']!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textoPrincipal,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
