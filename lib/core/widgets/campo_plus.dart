import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Campo de texto con el estilo de la app (texto de ayuda dentro del campo).
class CampoPlus extends StatelessWidget {
  const CampoPlus({
    super.key,
    required this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.minLines = 1,
    this.maxLines = 1,
    this.obscure = false,
    this.prefijo,
    this.sufijo,
    this.ayuda,
    this.capitalizar = TextCapitalization.none,
    this.autofillHints,
  });

  final String hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int minLines;
  final int maxLines;
  final bool obscure;
  final Widget? prefijo;
  final Widget? sufijo;
  final String? ayuda;
  final TextCapitalization capitalizar;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      minLines: obscure ? 1 : minLines,
      maxLines: obscure ? 1 : maxLines,
      obscureText: obscure,
      textCapitalization: capitalizar,
      autofillHints: autofillHints,
      decoration: decoracionNativa(
        context,
        hint,
        prefijo: prefijo,
        sufijo: sufijo,
        ayuda: ayuda,
      ),
    );
  }
}
