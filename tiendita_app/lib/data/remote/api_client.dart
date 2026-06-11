import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const baseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://161.132.52.91:8002');

const _kUploadSendTimeout = Duration(seconds: 30);
const _kUploadReceiveTimeout = Duration(seconds: 60);

class ApiClient {
  ApiClient._() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'access_token');
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final refreshed = await _getOrTriggerRefresh();
          if (refreshed) {
            final token = await _storage.read(key: 'access_token');
            error.requestOptions.headers['Authorization'] = 'Bearer $token';
            try {
              final response = await _dio.fetch(error.requestOptions);
              return handler.resolve(response);
            } catch (_) {
              return handler.next(error);
            }
          } else {
            await clearTokens();
            onSessionExpired?.call();
          }
        }
        handler.next(error);
      },
    ));
  }

  static final instance = ApiClient._();

  final _storage = const FlutterSecureStorage();
  final _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    contentType: 'application/json',
  ));

  // Registrado por AuthNotifier para forzar logout cuando el refresh falla
  void Function()? onSessionExpired;

  // Mutex: solo un refresh activo a la vez; N×401 paralelos esperan el mismo future
  Completer<bool>? _refreshCompleter;

  Future<bool> _getOrTriggerRefresh() async {
    if (_refreshCompleter != null) return _refreshCompleter!.future;
    _refreshCompleter = Completer<bool>();
    try {
      final success = await _tryRefresh();
      _refreshCompleter!.complete(success);
      return success;
    } catch (_) {
      _refreshCompleter!.complete(false);
      return false;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<bool> _tryRefresh() async {
    try {
      final rt = await _storage.read(key: 'refresh_token');
      if (rt == null) return false;
      final res = await Dio().post('$baseUrl/auth/refresh-token', data: {'refresh_token': rt});
      await saveTokens(res.data as Map<String, dynamic>);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveTokens(Map<String, dynamic> data) async {
    await Future.wait([
      _storage.write(key: 'access_token', value: data['access_token'] as String?),
      _storage.write(key: 'refresh_token', value: data['refresh_token'] as String?),
      _storage.write(key: 'rol', value: data['rol'] as String?),
      _storage.write(key: 'usuario_id', value: data['usuario_id'] as String?),
      _storage.write(key: 'nombre_completo', value: data['nombre_completo'] as String?),
    ]);
  }

  Future<void> clearTokens() async => _storage.deleteAll();

  Future<String?> getToken() => _storage.read(key: 'access_token');
  Future<String?> getRol() => _storage.read(key: 'rol');
  Future<String?> getNombre() => _storage.read(key: 'nombre_completo');
  Future<String?> getUsuarioId() => _storage.read(key: 'usuario_id');

  Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  // Upload con timeouts extendidos — usar para subida de imágenes
  Future<Response> postUpload(String path, {required FormData data}) =>
      _dio.post(
        path,
        data: data,
        options: Options(
          sendTimeout: _kUploadSendTimeout,
          receiveTimeout: _kUploadReceiveTimeout,
        ),
      );

  Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  Future<Response> delete(String path) => _dio.delete(path);
}

final api = ApiClient.instance;

String parseApiError(dynamic e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    switch (e.response?.statusCode) {
      case 400:
        return data is Map ? (data['detail'] ?? 'Datos inválidos').toString() : 'Datos inválidos';
      case 401:
        return 'Sesión expirada. Vuelve a iniciar sesión';
      case 403:
        return 'No tienes permiso para esta acción';
      case 404:
        return 'Recurso no encontrado';
      case 413:
        return 'La imagen es demasiado grande';
      case 422:
        return 'Datos del formulario inválidos';
      case 429:
        return 'Demasiados intentos. Espera un momento';
      case 500:
        return 'Error interno del servidor';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Sin respuesta del servidor. Verifica tu conexión';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Sin conexión al servidor';
    }
  }
  return 'Error inesperado. Intenta de nuevo';
}
