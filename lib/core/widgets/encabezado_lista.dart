import 'package:flutter/material.dart';

/// Título grande de una pantalla con, opcionalmente, un subtítulo (por
/// ejemplo, el correo de la cuenta) y un botón "+" redondo.
class EncabezadoLista extends StatelessWidget {
  const EncabezadoLista({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.onAgregar,
    this.tooltipAgregar = 'Agregar',
  });
  final String titulo;
  final String? subtitulo;
  final VoidCallback? onAgregar;
  final String tooltipAgregar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (subtitulo != null && subtitulo!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_circle_outlined,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            subtitulo!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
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
