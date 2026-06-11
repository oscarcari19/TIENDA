import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/remote/api_client.dart';
import '../../data/models/auth_models.dart';
import 'package:dio/dio.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.isLoading = false,
    this.rol,
    this.usuarioId,
    this.nombreCompleto,
    this.error,
  });

  final AuthStatus status;
  final bool isLoading;
  final String? rol;
  final String? usuarioId;
  final String? nombreCompleto;
  final String? error;

  // Getter de compatibilidad para el resto del código
  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    bool? isLoading,
    String? rol,
    String? usuarioId,
    String? nombreCompleto,
    String? error,
  }) =>
      AuthState(
        status: status ?? this.status,
        isLoading: isLoading ?? this.isLoading,
        rol: rol ?? this.rol,
        usuarioId: usuarioId ?? this.usuarioId,
        nombreCompleto: nombreCompleto ?? this.nombreCompleto,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    api.onSessionExpired = _onSessionExpired;
    _init();
  }

  // Llamado por el interceptor de Dio cuando el refresh falla
  void _onSessionExpired() {
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> _init() async {
    final stopwatch = Stopwatch()..start();
    try {
      // Lectura paralela de las 4 claves — evita 4 unlocks secuenciales del Keystore
      final results = await Future.wait<String?>([
        api.getToken(),
        api.getRol(),
        api.getNombre(),
        api.getUsuarioId(),
      ]).timeout(const Duration(seconds: 5));

      // Garantizar tiempo mínimo en splash para que la animación complete
      final elapsed = stopwatch.elapsed;
      const minSplash = Duration(milliseconds: 1500);
      if (elapsed < minSplash) {
        await Future.delayed(minSplash - elapsed);
      }

      final token = results[0];
      state = token != null
          ? AuthState(
              status: AuthStatus.authenticated,
              rol: results[1],
              nombreCompleto: results[2],
              usuarioId: results[3],
            )
          : const AuthState(status: AuthStatus.unauthenticated);
    } on TimeoutException {
      state = const AuthState(status: AuthStatus.unauthenticated);
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({required String celular, required String password, required String rol}) async {
    await api.clearTokens();
    state = const AuthState(status: AuthStatus.unknown, isLoading: true);
    try {
      final res = await api.post('/auth/login', data: {
        'celular': celular,
        'password': password,
        'rol': rol,
      });
      final token = TokenResponse.fromJson(res.data as Map<String, dynamic>);
      await api.saveTokens(res.data as Map<String, dynamic>);
      state = AuthState(
        status: AuthStatus.authenticated,
        rol: token.rol,
        usuarioId: token.usuarioId,
        nombreCompleto: token.nombreCompleto,
      );
      return true;
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: _parseError(e),
      );
      return false;
    }
  }

  Future<bool> registrarVendedora({
    required String nombre,
    required String celular,
    required String correo,
    required String password,
    required String whatsapp,
    String? nombreTienda,
  }) async {
    await api.clearTokens();
    state = const AuthState(status: AuthStatus.unknown, isLoading: true);
    try {
      final res = await api.post('/auth/registro/vendedora', data: {
        'nombre_completo': nombre,
        'celular': celular,
        'correo': correo,
        'password': password,
        'whatsapp_numero': whatsapp,
        'nombre_tienda': nombreTienda,
      });
      await api.saveTokens(res.data as Map<String, dynamic>);
      final t = TokenResponse.fromJson(res.data as Map<String, dynamic>);
      state = AuthState(
        status: AuthStatus.authenticated,
        rol: t.rol,
        usuarioId: t.usuarioId,
        nombreCompleto: t.nombreCompleto,
      );
      return true;
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, error: _parseError(e));
      return false;
    }
  }

  Future<bool> registrarComprador({
    required String nombre,
    required String celular,
    required String password,
    String? correo,
  }) async {
    await api.clearTokens();
    state = const AuthState(status: AuthStatus.unknown, isLoading: true);
    try {
      final res = await api.post('/auth/registro/comprador', data: {
        'nombre_completo': nombre,
        'celular': celular,
        'password': password,
        'correo': correo,
      });
      await api.saveTokens(res.data as Map<String, dynamic>);
      final t = TokenResponse.fromJson(res.data as Map<String, dynamic>);
      state = AuthState(
        status: AuthStatus.authenticated,
        rol: t.rol,
        usuarioId: t.usuarioId,
        nombreCompleto: t.nombreCompleto,
      );
      return true;
    } catch (e) {
      state = AuthState(status: AuthStatus.unauthenticated, error: _parseError(e));
      return false;
    }
  }

  Future<void> logout() async {
    await api.clearTokens();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<String?> changePassword({required String actual, required String nueva}) async {
    try {
      await api.post('/auth/cambiar-password', data: {
        'password_actual': actual,
        'password_nuevo': nueva,
      });
      return null;
    } catch (e) {
      return _parseError(e);
    }
  }

  String _parseError(dynamic e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['detail'] != null) return data['detail'].toString();
      if (e.response?.statusCode == 401) return 'Celular o contraseña incorrectos';
      if (e.response?.statusCode == 400) return 'Datos inválidos. Verifica e intenta de nuevo';
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return 'Sin conexión al servidor. Verifica que estés en la misma red Wi-Fi';
      }
    }
    return 'Error inesperado. Intenta de nuevo';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((_) => AuthNotifier());
