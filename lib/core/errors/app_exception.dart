class AppException implements Exception {
  final String message;
  final bool isNetwork;
  final bool isUnauthorized;

  /// true cuando la cuenta se creó pero falta confirmar el correo.
  final bool needsConfirmation;

  const AppException(
    this.message, {
    this.isNetwork = false,
    this.isUnauthorized = false,
    this.needsConfirmation = false,
  });

  @override
  String toString() => message;
}
