// ============================================================
// lib/config/api_config.dart
// Configuración de conexión al backend
// ============================================================

class ApiConfig {
  // Backend URL - cambiar según el ambiente
  static const String backendUrl = 'http://192.168.0.30:8000'; // IP del PC con backend
  // Para desarrollo local con emulador Android: 10.0.2.2:8000
  // Para dispositivo físico: usar la IP real del servidor
  
  // Endpoints
  static const String authEndpoint = '/auth';
  static const String usuariosEndpoint = '/usuarios';
  static const String vehiculosEndpoint = '/vehiculos';
  static const String incidentesEndpoint = '/incidentes';
  static const String notificacionesEndpoint = '/notificaciones';
  static const String tecnicosEndpoint = '/tecnicos';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
