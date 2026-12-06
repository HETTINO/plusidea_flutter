import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/storage/session_storage.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._storage);
  final ApiService _api;
  final SessionStorage _storage;

  @override
  Stream<void> get sesionExpirada => _api.sesionExpirada;

  Future<void> _guardar(dynamic d) async {
    final access = d['access_token'];
    final refresh = d['refresh_token'];
    if (access == null || refresh == null) {
      throw const AppException(
        'Cuenta creada. Revisa tu correo y confirma tu cuenta antes de iniciar sesión.',
        needsConfirmation: true,
      );
    }
    await _storage.save(access as String, refresh as String);
    final usuario = d['user'];
    if (usuario is Map && usuario['email'] is String) {
      await _storage.saveEmail(usuario['email'] as String);
    }
  }

  @override
  Future<String?> correoActual() => _storage.email;

  @override
  Future<void> signUp(String email, String password) async {
    final d = await _api.request('POST', '/auth/v1/signup',
        data: {'email': email, 'password': password}, auth: false);
    await _guardar(d);
  }

  @override
  Future<void> signIn(String email, String password) async {
    final d = await _api.request('POST', '/auth/v1/token',
        query: {'grant_type': 'password'},
        data: {'email': email, 'password': password},
        auth: false);
    await _guardar(d);
  }

  @override
  Future<void> signOut() async {
    try {
      await _api.request('POST', '/auth/v1/logout', query: {'scope': 'local'});
    } on AppException {
      // Si falla la red, igual se cierra la sesión local.
    } finally {
      await _storage.clear();
    }
  }

  @override
  Future<bool> restoreSession() async {
    if (!await _storage.haySesion) return false;
    try {
      final usuario = await _api.request('GET', '/auth/v1/user');
      if (usuario is Map && usuario['email'] is String) {
        await _storage.saveEmail(usuario['email'] as String);
      }
      return true;
    } on AppException catch (e) {
      if (e.isNetwork) return true; // hay token; la UI mostrará el reintento
      await _storage.clear();
      return false;
    }
  }
}
