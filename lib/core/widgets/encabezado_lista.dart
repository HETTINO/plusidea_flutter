import 'package:flutter/material.dart';

/// Título grande de una pantalla con, opcionalmente, un botón "+" redondo.
class EncabezadoLista extends StatelessWidget {
  const EncabezadoLista({
    super.key,
    required this.titulo,
    this.onAgregar,
    this.tooltipAgregar = 'Agregar',
  });
  final String titulo;
  final VoidCallback? onAgregar;
  final String tooltipAgregar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (onAgregar != null)
            IconButton.filled(
              tooltip: tooltipAgregar,
              onPressed: onAgregar,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }
}
