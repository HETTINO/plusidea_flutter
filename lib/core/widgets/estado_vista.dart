import 'package:flutter/material.dart';
import '../state/view_state.dart';

/// Muestra carga, error con botón Reintentar, estado vacío o el contenido.
class EstadoVista extends StatelessWidget {
  const EstadoVista({
    super.key,
    required this.estado,
    required this.error,
    required this.onReintentar,
    required this.child,
    this.mensajeVacio = '',
    this.iconoVacio = Icons.inbox_outlined,
  });

  final ViewState estado;
  final String error;
  final String mensajeVacio;
  final VoidCallback onReintentar;
  final Widget child;
  final IconData iconoVacio;

  @override
  Widget build(BuildContext context) {
    switch (estado) {
      case ViewState.cargando:
        return const Center(child: CircularProgressIndicator());
      case ViewState.error:
        return _Mensaje(
          icono: Icons.cloud_off_outlined,
          texto: error,
          boton: FilledButton.icon(
            onPressed: onReintentar,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        );
      case ViewState.vacio:
        return _Mensaje(icono: iconoVacio, texto: mensajeVacio);
      case ViewState.datos:
        return child;
    }
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({required this.icono, required this.texto, this.boton});
  final IconData icono;
  final String texto;
  final Widget? boton;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(texto, textAlign: TextAlign.center),
            if (boton != null) ...[
              const SizedBox(height: 16),
              boton!,
            ],
          ],
        ),
      ),
    );
  }
}
