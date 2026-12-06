String? validarCorreo(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'Ingresa tu correo';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
  return ok ? null : 'Correo no válido';
}

String? validarContrasena(String? v) {
  final t = v ?? '';
  if (t.isEmpty) return 'Ingresa tu contraseña';
  if (t.length < 6) return 'Mínimo 6 caracteres';
  return null;
}

String? validarObligatorio(String? v, String mensaje) =>
    (v == null || v.trim().isEmpty) ? mensaje : null;

/// El pago acordado debe ser un número mayor a 0.
String? validarPago(String? v) {
  final t = (v ?? '').trim().replaceAll(',', '.');
  if (t.isEmpty) return 'Escribe el pago acordado';
  final n = double.tryParse(t);
  if (n == null) return 'Escribe un número válido';
  if (n <= 0) return 'El pago debe ser mayor a 0';
  if (n > 99999999) return 'El monto es demasiado grande';
  return null;
}
