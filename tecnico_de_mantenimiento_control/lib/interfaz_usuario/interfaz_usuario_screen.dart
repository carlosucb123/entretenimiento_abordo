
import 'package:flutter/material.dart';
import 'package:tecnico_de_mantenimiento_control/interfaz_usuario/funciones_botones/servidor_pruebas/servidor_screen.dart';

import 'interfaz_usuario_controller.dart';
import 'interfaz_usuario_styles.dart';

import 'funciones_botones/inicio/inicio_screen.dart';
import 'funciones_botones/registrar_pasajeros/registrar_pasajeros_screen.dart';
import 'funciones_botones/consultar_pasajeros/consultar_pasajeros_screen.dart';
import 'funciones_botones/editar_pasajeros/editar_pasajeros_screen.dart';
import 'funciones_botones/catalogo_juegos/catalogo_juegos_screen.dart';
import 'funciones_botones/catalogo_musica/catalogo_musica_screen.dart';
import 'funciones_botones/catalogo_peliculas/catalogo_peliculas_screen.dart';
import 'funciones_botones/editar_perfil/editar_perfil_screen.dart';

class InterfazUsuarioScreen extends StatefulWidget {
  const InterfazUsuarioScreen({super.key});

  @override
  State<InterfazUsuarioScreen> createState() =>
      _InterfazUsuarioScreenState();
}

class _InterfazUsuarioScreenState
    extends State<InterfazUsuarioScreen> {
  final InterfazUsuarioController _controller =
      InterfazUsuarioController();

  final List<IconData> iconos = [
    Icons.home_rounded,
    Icons.person_add_alt_1_rounded,
    Icons.people_alt_rounded,
    Icons.edit_note_rounded,
    Icons.sports_esports_rounded,
    Icons.music_note_rounded,
    Icons.movie_rounded,
    Icons.manage_accounts_rounded,
  ];

  Widget obtenerPantalla() {
    switch (_controller.opcionSeleccionada) {
      case 0:
        return const InicioScreen();
      case 1:
        return const RegistrarPasajerosScreen();
      case 2:
        return const ConsultarPasajerosScreen();
      case 3:
        return const EditarPasajerosScreen();
      case 4:
        return const CatalogoJuegosScreen();
      case 5:
        return const CatalogoMusicaScreen();
      case 6:
        return const CatalogoPeliculasScreen();
      case 7:
        return const EditarPerfilScreen();
      default:
        return const InicioScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: InterfazUsuarioStyles.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: InterfazUsuarioStyles.sidebar,
        foregroundColor: InterfazUsuarioStyles.textPrimary,
        title: Row(
          children: [
            Image.asset(
              'picture/logo_2.png',
              width: 100,
              height: 64,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              'Plataforma de Mantenimiento',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Salir'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFF43F5E),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: InterfazUsuarioStyles.backgroundDecoration(),
        child: Row(
          children: [
            // MENÚ LATERAL
            Container(
              width: 245,
              decoration:
                  InterfazUsuarioStyles.sidebarDecoration(),
              child: Column(
                children: [
                  const SizedBox(height: 26),
                  Container(
                    width: 64,
                    height: 64,
                    decoration:
                        InterfazUsuarioStyles.logoBadgeDecoration(),
                    child: const Icon(
                      Icons.engineering_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Panel del técnico',
                    style: TextStyle(
                      color: InterfazUsuarioStyles.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Control a bordo',
                    style: TextStyle(
                      color: InterfazUsuarioStyles.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20),
                    child: Divider(
                      color:
                          InterfazUsuarioStyles.borderSubtle,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      itemCount: _controller.opciones.length,
                      itemBuilder: (context, index) {
                        final seleccionado =
                            _controller.opcionSeleccionada ==
                                index;

                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: 6),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(12),
                            onTap: () {
                              setState(() {
                                _controller
                                    .seleccionarOpcion(index);
                              });
                            },
                            child: AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 200),
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: seleccionado
                                  ? InterfazUsuarioStyles
                                      .selectedItemDecoration()
                                  : BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                              child: Row(
                                children: [
                                  Icon(
                                    iconos[index],
                                    size: 20,
                                    color: seleccionado
                                        ? InterfazUsuarioStyles
                                            .secondary
                                        : InterfazUsuarioStyles
                                            .textSecondary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _controller.opciones[index],
                                      style: TextStyle(
                                        color: seleccionado
                                            ? InterfazUsuarioStyles
                                                .textPrimary
                                            : InterfazUsuarioStyles
                                                .textSecondary,
                                        fontSize: 13.5,
                                        fontWeight: seleccionado
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  if (seleccionado)
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration:
                                          const BoxDecoration(
                                        color:
                                            InterfazUsuarioStyles
                                                .secondary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // ESTADO DEL SERVIDOR
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color:
                            InterfazUsuarioStyles.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              InterfazUsuarioStyles.borderSubtle,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 9,
                            color: Color(0xFF10B981),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Servidor IFE activo',
                              style: TextStyle(
                                fontSize: 12,
                                color: InterfazUsuarioStyles
                                    .textSecondary,
                              ),
                            ),
                          ),

                          // BOTÓN PARA VER EL SERVIDOR
                          IconButton(
                            tooltip: 'Ver estado del servidor',
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 20,
                              color: Colors.blue,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ServidorScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PANTALLA DEL BOTÓN SELECCIONADO
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: obtenerPantalla(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
