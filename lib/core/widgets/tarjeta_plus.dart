import 'package:flutter/material.dart';

/// Tarjeta de Material 3 (relleno suave, esquinas de 16) como la de la app
/// nativa.
class TarjetaPlus extends StatelessWidget {
  const TarjetaPlus({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(12),
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(16);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: radio,
      child: InkWell(
        borderRadius: radio,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
