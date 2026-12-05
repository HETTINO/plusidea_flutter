class AppException implements Exception {
  final String message;
  final bool isNetwork;
  final bool isUnauthorized;
  const AppException(this.message,
      {this.isNetwork = false, this.isUnauthorized = false});

  @override
  String toString() => message;
}