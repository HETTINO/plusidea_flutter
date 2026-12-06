import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/theme_view_model.dart';
import '../../../../core/widgets/tarjeta_plus.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';

/// Ajustes: tema claro u oscuro (guardado en shared_preferences) y cierre
/// de sesión.
class AjustesPage extends StatelessWidget {
  const AjustesPage({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres cerrar tu sesión?'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      await auth.cerrarSesion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeViewModel>();
    final auth = context.watch<AuthViewModel>();
    final textos = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Ajustes',
                style: textos.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TarjetaPlus(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tema oscuro',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          tema.oscuro ? 'Oscuro' : 'Claro',
                          style: textos.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: tema.oscuro,
                    onChanged: (_) => tema.alternar(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TarjetaPlus(
              onTap: () => _cerrarSesion(context),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.logout, color: cs.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cerrar sesión',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          auth.email ?? 'Salir de tu cuenta',
                          style: textos.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TarjetaPlus(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Acerca de Plusidea',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Organiza y centraliza la información de cada proyecto de contenido.',
                    style: textos.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
