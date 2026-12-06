import 'package:flutter/material.dart';

/// Caja de texto para avisos (informativos) o errores dentro de un formulario.
class MensajeCaja extends StatelessWidget {
  const MensajeCaja({super.key, required this.texto, this.esError = false});
  final String texto;
  final bool esError;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: esError ? cs.errorContainer : cs.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: esError ? cs.onErrorContainer : cs.onSecondaryContainer,
        ),
      ),
    );
  }
}
