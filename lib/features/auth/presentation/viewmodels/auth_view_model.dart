import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus { desconocido, autenticado, noAutenticado }

/// Estado de la sesión. El router lo escucha para proteger las pantallas.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo) {
    _sub = _repo.sesionExpirada.listen((_) {
      _status = AuthStatus.noAutenticado;
      _error = 'Tu sesión expiró. Inicia sesión de nuevo.';
      notifyListeners();
    });
  }

  final AuthRepository _repo;
  StreamSubscription<void>? _sub;

  AuthStatus _status = AuthStatus.desconocido;
  bool _cargando = false;
  String? _error;
  String? _aviso;
  String? _email;

  AuthStatus get status => _status;
  bool get cargando => _cargando;
  String? get error => _error;
  String? get aviso => _aviso;

  /// Correo de la cuenta con la sesión iniciada.
  String? get email => _email;

  /// Se llama desde la pantalla de bienvenida: restaura la sesión guardada.
  Future<void> iniciar() async {
    try {
      final ok = await _repo.restoreSession();
      _status = ok ? AuthStatus.autenticado : AuthStatus.noAutenticado;
      if (ok) _email = await _repo.correoActual();
    } catch (_) {
      _status = AuthStatus.noAutenticado;
    }
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) => _ejecutar(() async {
        await _repo.signIn(email.trim(), password);
        _email = await _repo.correoActual();
        _status = AuthStatus.autenticado;
      });

  Future<bool> signUp(String email, String password) => _ejecutar(() async {
        await _repo.signUp(email.trim(), password);
        _email = await _repo.correoActual();
        _status = AuthStatus.autenticado;
      });

  Future<void> cerrarSesion() async {
    await _repo.signOut();
    _email = null;
    _error = null;
    _aviso = null;
    _status = AuthStatus.noAutenticado;
    notifyListeners();
  }

  void limpiarMensajes() {
    _error = null;
    _aviso = null;
    notifyListeners();
  }

  Future<bool> _ejecutar(Future<void> Function() accion) async {
    _cargando = true;
    _error = null;
    _aviso = null;
    notifyListeners();
    try {
      await accion();
      return true;
    } on AppException catch (e) {
      if (e.needsConfirmation) {
        _aviso = e.message;
      } else {
        _error = e.message;
      }
      return false;
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
