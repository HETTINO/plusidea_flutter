import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Diálogo con uno o varios campos de texto. Devuelve la lista de textos
/// escritos (en el mismo orden que [etiquetas]) o null si se cancela.
/// Los primeros [obligatorios] campos no pueden quedar vacíos.
Future<List<String>?> pedirTextos(
  BuildContext context, {
  required String titulo,
  required List<String> etiquetas,
  int obligatorios = 1,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _DialogoTextos(
      titulo: titulo,
      etiquetas: etiquetas,
      obligatorios: obligatorios,
    ),
  );
}

class _DialogoTextos extends StatefulWidget {
  const _DialogoTextos({
    required this.titulo,
    required this.etiquetas,
    required this.obligatorios,
  });
  final String titulo;
  final List<String> etiquetas;
  final int obligatorios;

  @override
  State<_DialogoTextos> createState() => _DialogoTextosState();
}

class _DialogoTextosState extends State<_DialogoTextos> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _ctrls = List.generate(
    widget.etiquetas.length,
    (i) => TextEditingController(),
  );

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(widget.titulo),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _ctrls.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextFormField(
                  controller: _ctrls[i],
                  autofocus: i == 0,
                  decoration: decoracionNativa(context, widget.etiquetas[i]),
                  validator: i < widget.obligatorios
                      ? (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo obligatorio'
                          : null
                      : null,
                ),
              ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(
                context,
                _ctrls.map((c) => c.text.trim()).toList(),
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
