// ============================================================
// lib/core/services/auth_service.dart
// Servicio de autenticación (CU1)
// ============================================================

import 'package:dio/dio.dart';
import '../../config/api_config.dart';

class AuthService {
  late Dio _dio;

  AuthService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.backendUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
      ),
    );
  }

  /// Login de usuario existente
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.authEndpoint}/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      }

      throw Exception('Error en login: ${response.statusCode}');
    } on DioException catch (e) {
      throw Exception('Error de conexión: ${e.message}');
    }
  }

  /// Registro de nuevo cliente (CU1)
  /// ⚠️ NO IMPLEMENTADO - El backend no tiene endpoint de registro
  /// Los usuarios deben ser creados desde el backend directamente
  Future<RegisterResponse> register({
    required String nombre,
    required String email,
    required String password,
    required String telefono,
  }) async {
    throw Exception('El registro no está disponible en esta versión. Contacta al administrador.');
  }

  /// Logout
  Future<void> logout() async {
    // Implementar lógica de logout en el backend si es necesario
  }

  /// Verificar token
  Future<bool> verifyToken(String token) async {
    try {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      final response = await _dio.get('${ApiConfig.usuariosEndpoint}/me');
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

class LoginResponse {
  final String token;
  final int usuarioId;
  final String nombre;
  final String email;
  final String rol;

  LoginResponse({
    required this.token,
    required this.usuarioId,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['access_token'] ?? '',
      usuarioId: json['id_usuario'] ?? json['usuario_id'] ?? 0,
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
      rol: json['rol'] ?? 'cliente',
    );
  }
}

class RegisterResponse {
  final String token;
  final int usuarioId;
  final String mensaje;

  RegisterResponse({
    required this.token,
    required this.usuarioId,
    required this.mensaje,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      token: json['access_token'] ?? '',
      usuarioId: json['usuario_id'] ?? 0,
      mensaje: json['message'] ?? 'Registro exitoso',
    );
  }
}
