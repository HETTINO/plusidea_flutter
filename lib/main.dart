import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/network/api_service.dart';
import 'core/router/app_router.dart';
import 'core/storage/session_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_view_model.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/viewmodels/auth_view_model.dart';
import 'features/empresas/data/repositories/empresa_repository_impl.dart';
import 'features/empresas/domain/repositories/empresa_repository.dart';
import 'features/empresas/presentation/viewmodels/empresas_view_model.dart';
import 'features/locaciones/data/repositories/locacion_repository_impl.dart';
import 'features/locaciones/domain/repositories/locacion_repository.dart';
import 'features/locaciones/presentation/viewmodels/locaciones_view_model.dart';
import 'features/proyectos/data/repositories/proyecto_repository_impl.dart';
import 'features/proyectos/domain/repositories/proyecto_repository.dart';
import 'features/proyectos/domain/usecases/actualizar_proyecto.dart';
import 'features/proyectos/domain/usecases/crear_proyecto.dart';
import 'features/proyectos/presentation/viewmodels/proyectos_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = SessionStorage();
  final api = ApiService(storage);
  runApp(PlusideaApp(storage: storage, api: api));
}

class PlusideaApp extends StatelessWidget {
  const PlusideaApp({super.key, required this.storage, required this.api});
  final SessionStorage storage;
  final ApiService api;

  @override
  Widget build(BuildContext context) {
    // Aquí se entregan las dependencias con Provider: los ViewModels reciben
    // los repositorios por el constructor y nunca crean Dio ni ApiService.
    return MultiProvider(
      providers: [
        // Capa de datos
        Provider<AuthRepository>(
          create: (_) => AuthRepositoryImpl(api, storage),
        ),
        Provider<EmpresaRepository>(create: (_) => EmpresaRepositoryImpl(api)),
        Provider<LocacionRepository>(
          create: (_) => LocacionRepositoryImpl(api),
        ),
        Provider<ProyectoRepository>(
          create: (_) => ProyectoRepositoryImpl(api),
        ),
        // Caso de uso (regla de negocio)
        Provider<CrearProyecto>(
          create: (c) => CrearProyecto(
            c.read<ProyectoRepository>(),
            c.read<EmpresaRepository>(),
            c.read<LocacionRepository>(),
          ),
        ),
        Provider<ActualizarProyecto>(
          create: (c) => ActualizarProyecto(
            c.read<ProyectoRepository>(),
            c.read<EmpresaRepository>(),
            c.read<LocacionRepository>(),
          ),
        ),
        // ViewModels globales
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel()..cargar(),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (c) => AuthViewModel(c.read<AuthRepository>()),
        ),
        ChangeNotifierProvider<EmpresasViewModel>(
          create: (c) => EmpresasViewModel(c.read<EmpresaRepository>()),
        ),
        ChangeNotifierProvider<LocacionesViewModel>(
          create: (c) => LocacionesViewModel(c.read<LocacionRepository>()),
        ),
        ChangeNotifierProvider<ProyectosViewModel>(
          create: (c) => ProyectosViewModel(c.read<ProyectoRepository>()),
        ),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  // El router se crea una sola vez y escucha a AuthViewModel.
  late final GoRouter _router = crearRouter(context.read<AuthViewModel>());

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeViewModel>();
    return MaterialApp.router(
      title: 'Plusidea',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      darkTheme: AppTheme.oscuro,
      themeMode: tema.modo,
      routerConfig: _router,
    );
  }
}
