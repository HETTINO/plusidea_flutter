import 'package:flutter/material.dart';

/// Logo de Plusidea (assets/images/logo.png). Con [enTarjeta] se dibuja
/// sobre un cuadro blanco redondeado, ideal para fondos de color.
class LogoPlusidea extends StatelessWidget {
  const LogoPlusidea({super.key, this.tam = 96, this.enTarjeta = false});
  final double tam;
  final bool enTarjeta;

  @override
  Widget build(BuildContext context) {
    final imagen = Image.asset(
      'assets/images/logo.png',
      width: tam,
      height: tam,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => Icon(
        Icons.lightbulb_outline,
        size: tam,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
    if (!enTarjeta) return imagen;
    return Container(
      padding: EdgeInsets.all(tam * 0.16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(tam * 0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: imagen,
    );
  }
}
