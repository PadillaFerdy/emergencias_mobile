import 'package:dio/dio.dart';
import '../../config/api_config.dart';
import './storage_service.dart';

class VehicleService {
  final Dio dio;
  final StorageService storageService;

  VehicleService({required this.dio, required this.storageService});

  // GET /vehiculos - Listar vehículos del usuario
  Future<List<VehicleModel>> getMyVehicles() async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.vehiculosEndpoint}/',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => VehicleModel.fromJson(json)).toList();
      }
      throw Exception('Error al obtener vehículos');
    } on DioException catch (e) {
      throw Exception('Error de conexión: ${e.message}');
    }
  }

  // GET /vehiculos/{id} - Obtener vehículo específico
  Future<VehicleModel> getVehicleById(int vehicleId) async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.vehiculosEndpoint}/$vehicleId',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return VehicleModel.fromJson(response.data);
      }
      throw Exception('Vehículo no encontrado');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // POST /vehiculos - Crear nuevo vehículo
  Future<VehicleModel> createVehicle({
    required String placa,
    required String marca,
    required String modelo,
    required String color,
  }) async {
    try {
      final response = await dio.post(
        '${ApiConfig.backendUrl}${ApiConfig.vehiculosEndpoint}/',
        data: {
          'placa': placa,
          'marca': marca,
          'modelo': modelo,
          'color': color,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 201) {
        return VehicleModel.fromJson(response.data);
      }
      throw Exception('Error al crear vehículo');
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw Exception('Esta placa ya está registrada');
      }
      throw Exception('Error: ${e.message}');
    }
  }

  // PATCH /vehiculos/{id} - Actualizar vehículo
  Future<VehicleModel> updateVehicle(
    int vehicleId, {
    String? placa,
    String? marca,
    String? modelo,
    String? color,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (placa != null) data['placa'] = placa;
      if (marca != null) data['marca'] = marca;
      if (modelo != null) data['modelo'] = modelo;
      if (color != null) data['color'] = color;

      final response = await dio.patch(
        '${ApiConfig.backendUrl}${ApiConfig.vehiculosEndpoint}/$vehicleId',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return VehicleModel.fromJson(response.data);
      }
      throw Exception('Error al actualizar vehículo');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // DELETE /vehiculos/{id} - Eliminar vehículo
  Future<void> deleteVehicle(int vehicleId) async {
    try {
      final response = await dio.delete(
        '${ApiConfig.backendUrl}${ApiConfig.vehiculosEndpoint}/$vehicleId',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Error al eliminar vehículo');
      }
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }
}

// Modelo de datos para Vehículo
class VehicleModel {
  final int idVehiculo;
  final int usuarioId;
  final String placa;
  final String? marca;
  final String? modelo;
  final String? color;

  VehicleModel({
    required this.idVehiculo,
    required this.usuarioId,
    required this.placa,
    this.marca,
    this.modelo,
    this.color,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      idVehiculo: json['id_vehiculo'],
      usuarioId: json['usuario_id'],
      placa: json['placa'],
      marca: json['marca'],
      modelo: json['modelo'],
      color: json['color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_vehiculo': idVehiculo,
      'usuario_id': usuarioId,
      'placa': placa,
      'marca': marca,
      'modelo': modelo,
      'color': color,
    };
  }
}
