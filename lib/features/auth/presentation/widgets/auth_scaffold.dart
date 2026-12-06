import 'package:flutter/material.dart';
import '../../../../core/widgets/logo_plusidea.dart';

/// Fondo común de login y registro, con el mismo estilo de la pantalla de
/// bienvenida: logo, nombre, lema y el formulario debajo.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.titulo, required this.child});
  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: const LogoPlusidea(tam: 104),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'PLUSIDEA',
                    textAlign: TextAlign.center,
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
                  const SizedBox(height: 32),
                  Text(
                    titulo,
                    style: tema.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
