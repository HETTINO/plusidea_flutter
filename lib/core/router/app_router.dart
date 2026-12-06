import 'package:go_router/go_router.dart';
import '../../features/ajustes/presentation/pages/ajustes_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/registro_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/viewmodels/auth_view_model.dart';
import '../../features/empresas/presentation/pages/empresas_page.dart';
import '../../features/locaciones/presentation/pages/locaciones_page.dart';
import '../../features/proyectos/presentation/pages/proyecto_detalle_page.dart';
import '../../features/proyectos/presentation/pages/proyecto_form_page.dart';
import '../../features/proyectos/presentation/pages/proyectos_page.dart';
import 'home_shell.dart';

/// Rutas de la app. El `redirect` protege las pantallas: sin sesión solo se
/// puede entrar a /login y /registro.
GoRouter crearRouter(AuthViewModel auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final ruta = state.matchedLocation;
      final publica = ruta == '/login' || ruta == '/registro';

      switch (auth.status) {
        case AuthStatus.desconocido:
          return ruta == '/splash' ? null : '/splash';
        case AuthStatus.noAutenticado:
          return publica ? null : '/login';
        case AuthStatus.autenticado:
          if (publica || ruta == '/splash') return '/proyectos';
          return null;
      }
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/registro',
        builder: (context, state) => const RegistroPage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            HomeShell(ubicacion: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/proyectos',
            builder: (context, state) => const ProyectosPage(),
          ),
          GoRoute(
            path: '/empresas',
            builder: (context, state) => const EmpresasPage(),
          ),
          GoRoute(
            path: '/locaciones',
            builder: (context, state) => const LocacionesPage(),
          ),
          GoRoute(
            path: '/ajustes',
            builder: (context, state) => const AjustesPage(),
          ),
        ],
      ),
      // "nuevo" va antes que ":id" para que no se confunda con un id.
      GoRoute(
        path: '/proyectos/nuevo',
        builder: (context, state) => const ProyectoFormPage(),
      ),
      GoRoute(
        path: '/proyectos/:id/editar',
        builder: (context, state) => ProyectoFormPage(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/proyectos/:id',
        builder: (context, state) => ProyectoDetallePage(
          id: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  );
}
