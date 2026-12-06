import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Guarda los tokens JWT de forma segura (nunca en shared_preferences).
class SessionStorage {
  SessionStorage([FlutterSecureStorage? s])
      : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';
  static const _kEmail = 'user_email';

  Future<void> save(String access, String refresh) async {
    await _s.write(key: _kAccess, value: access);
    await _s.write(key: _kRefresh, value: refresh);
  }

  /// Correo de la cuenta con la sesión iniciada (solo para mostrarlo).
  Future<void> saveEmail(String email) => _s.write(key: _kEmail, value: email);
  Future<String?> get email => _s.read(key: _kEmail);

  Future<String?> get accessToken => _s.read(key: _kAccess);
  Future<String?> get refreshToken => _s.read(key: _kRefresh);
  Future<bool> get haySesion async => (await refreshToken) != null;

  Future<void> clear() async {
    await _s.delete(key: _kAccess);
    await _s.delete(key: _kRefresh);
    await _s.delete(key: _kEmail);
  }
}
