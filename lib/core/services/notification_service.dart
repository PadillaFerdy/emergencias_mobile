import 'package:dio/dio.dart';
import '../../config/api_config.dart';
import './storage_service.dart';

class NotificationService {
  final Dio dio;
  final StorageService storageService;

  NotificationService({required this.dio, required this.storageService});

  // GET /notificaciones/mis-notificaciones - Obtener notificaciones del usuario (CU15)
  Future<List<NotificationModel>> getMyNotifications() async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.notificacionesEndpoint}/mis-notificaciones',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => NotificationModel.fromJson(json)).toList();
      }
      throw Exception('Error al obtener notificaciones');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // GET /notificaciones/no-leidas - Contar notificaciones no leídas
  Future<int> getUnreadCount() async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.notificacionesEndpoint}/no-leidas',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data['total_no_leidas'] ?? 0;
      }
      throw Exception('Error al obtener conteo');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // PATCH /notificaciones/{id}/leer - Marcar como leída
  Future<NotificationModel> markAsRead(int notificationId) async {
    try {
      final response = await dio.patch(
        '${ApiConfig.backendUrl}${ApiConfig.notificacionesEndpoint}/$notificationId/leer',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return NotificationModel.fromJson(response.data);
      }
      throw Exception('Error al marcar como leída');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }
}

// Modelo de datos para Notificación
class NotificationModel {
  final int idNotificacion;
  final String titulo;
  final String mensaje;
  final bool leidoBoolean;
  final DateTime fechaCreacion;

  NotificationModel({
    required this.idNotificacion,
    required this.titulo,
    required this.mensaje,
    required this.leidoBoolean,
    required this.fechaCreacion,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      idNotificacion: json['id_notificacion'],
      titulo: json['titulo'] ?? 'Notificación',
      mensaje: json['mensaje'] ?? '',
      leidoBoolean: json['leido_boolean'] ?? false,
      fechaCreacion: DateTime.parse(json['fecha_creacion_timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_notificacion': idNotificacion,
      'titulo': titulo,
      'mensaje': mensaje,
      'leido_boolean': leidoBoolean,
      'fecha_creacion_timestamp': fechaCreacion.toIso8601String(),
    };
  }
}
