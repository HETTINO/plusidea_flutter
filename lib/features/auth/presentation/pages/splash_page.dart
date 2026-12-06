import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/logo_plusidea.dart';
import '../viewmodels/auth_view_model.dart';

/// Pantalla de bienvenida: comprueba si hay una sesión guardada. El router
/// decide después si va al login o a los proyectos.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().iniciar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: const LogoPlusidea(tam: 130),
              ),
              const SizedBox(height: 32),
              Text(
                'PLUSIDEA',
                style: tema.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Organiza tus grabaciones sin esfuerzo',
                textAlign: TextAlign.center,
                style: tema.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
