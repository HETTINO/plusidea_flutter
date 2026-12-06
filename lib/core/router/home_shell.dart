import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Contenedor con la barra de navegación inferior (Proyectos, Empresas,
/// Locaciones y Ajustes). El contenido de cada pestaña llega en [child].
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.ubicacion, required this.child});
  final String ubicacion;
  final Widget child;

  static const _rutas = ['/proyectos', '/empresas', '/locaciones', '/ajustes'];

  int get _indice {
    if (ubicacion.startsWith('/empresas')) return 1;
    if (ubicacion.startsWith('/locaciones')) return 2;
    if (ubicacion.startsWith('/ajustes')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => context.go(_rutas[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu), label: 'Proyectos'),
          NavigationDestination(icon: Icon(Icons.home), label: 'Empresas'),
          NavigationDestination(
            icon: Icon(Icons.location_on),
            label: 'Locaciones',
          ),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Ajustes'),
        ],
      ),
    );
  }
}
