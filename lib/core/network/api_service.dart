import 'dart:async';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/session_storage.dart';

/// Punto único de acceso al servicio remoto (Supabase por REST) con dio.
class ApiService {
  ApiService(this._storage)
      : _dio = Dio(_options()),
        _refreshDio = Dio(_options()) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: _onRequest,
      onError: _onError,
    ));
  }

  final SessionStorage _storage;
  final Dio _dio;
  final Dio _refreshDio; // sin interceptores, solo para renovar el token
  final _expirada = StreamController<void>.broadcast();
  Future<bool?>? _renovando;

  /// Emite cuando la sesión ya no se puede renovar (hay que ir al login).
  Stream<void> get sesionExpirada => _expirada.stream;

  static BaseOptions _options() => BaseOptions(
        baseUrl: AppConfig.supabaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'apikey': AppConfig.supabaseKey,
          'Content-Type': 'application/json',
        },
      );

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? data,
    Map<String, dynamic>? headers,
    bool auth = true,
  }) async {
    try {
      final res = await _dio.request(
        path,
        data: data,
        queryParameters: query,
        options:
            Options(method: method, headers: headers, extra: {'auth': auth}),
      );
      return res.data;
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> _onRequest(
      RequestOptions o, RequestInterceptorHandler h) async {
    if (o.extra['auth'] != false) {
      final t = await _storage.accessToken;
      if (t != null) o.headers['Authorization'] = 'Bearer $t';
    }
    h.next(o);
  }

  Future<void> _onError(DioException e, ErrorInterceptorHandler h) async {
    final o = e.requestOptions;
    final puedeRenovar = e.response?.statusCode == 401 &&
        o.extra['auth'] != false &&
        o.extra['retried'] != true;
    if (!puedeRenovar) return h.next(e);

    final r = await _renovarToken();
    if (r == null) {
      // No se pudo renovar por falta de red: se conserva la sesión.
      return h.next(DioException(
          requestOptions: o, type: DioExceptionType.connectionError));
    }
    if (!r) {
      await _storage.clear();
      _expirada.add(null);
      return h.next(e);
    }
    try {
      o.extra['retried'] = true;
      h.resolve(await _dio.fetch(o));
    } on DioException catch (e2) {
      h.next(e2);
    }
  }

  // true = renovado, false = rechazado, null = sin conexión
  Future<bool?> _renovarToken() =>
      _renovando ??= _hacerRenovacion().whenComplete(() => _renovando = null);

  Future<bool?> _hacerRenovacion() async {
    final rt = await _storage.refreshToken;
    if (rt == null) return false;
    try {
      final r = await _refreshDio.post(
        '/auth/v1/token',
        queryParameters: {'grant_type': 'refresh_token'},
        data: {'refresh_token': rt},
      );
      await _storage.save(
          r.data['access_token'] as String, r.data['refresh_token'] as String);
      return true;
    } on DioException catch (e) {
      return e.response == null ? null : false;
    }
  }

  AppException _mapError(DioException e) {
    if (e.response == null && e.type != DioExceptionType.cancel) {
      return const AppException(
          'No hay conexión con el servidor. Revisa tu internet e inténtalo de nuevo.',
          isNetwork: true);
    }
    final code = e.response?.statusCode;
    final data = e.response?.data;
    String? codigo, msg;
    if (data is Map) {
      codigo = (data['error_code'] ?? data['code'])?.toString();
      msg = (data['msg'] ?? data['message'] ?? data['error_description'])
          ?.toString();
    }
    switch (codigo) {
      case 'invalid_credentials':
        return const AppException('Correo o contraseña incorrectos.');
      case 'email_not_confirmed':
        return const AppException(
            'Debes confirmar tu correo antes de iniciar sesión.');
      case 'user_already_exists':
      case 'email_exists':
        return const AppException('Ese correo ya está registrado.');
      case 'weak_password':
        return const AppException(
            'La contraseña es muy débil (mínimo 6 caracteres).');
      case 'over_email_send_rate_limit':
        return const AppException(
            'Se enviaron demasiados correos. Espera unos minutos.');
      case '23503':
        return const AppException(
            'No se puede completar: el registro está relacionado con otros datos.');
    }
    if (code == 401) {
      return const AppException('Tu sesión expiró. Inicia sesión de nuevo.',
          isUnauthorized: true);
    }
    if (code == 429) {
      return const AppException('Demasiados intentos. Espera un momento.');
    }
    if (code != null && code >= 500) {
      return const AppException('El servidor no responde. Inténtalo más tarde.');
    }
    return AppException(msg ?? 'Ocurrió un error inesperado.');
  }
}
