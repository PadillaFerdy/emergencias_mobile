// ============================================================
// lib/data/models/vehicle.dart
// Modelo de datos del Vehículo
// ============================================================

class Vehicle {
  final int id;
  final int usuarioId;
  final String placa;
  final String marca;
  final String modelo;
  final int ano;
  final String? color;
  final String? vin;
  final DateTime createdAt;

  Vehicle({
    required this.id,
    required this.usuarioId,
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.ano,
    this.color,
    this.vin,
    required this.createdAt,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'],
      usuarioId: json['usuario_id'],
      placa: json['placa'],
      marca: json['marca'],
      modelo: json['modelo'],
      ano: json['ano'],
      color: json['color'],
      vin: json['vin'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'placa': placa,
      'marca': marca,
      'modelo': modelo,
      'ano': ano,
      'color': color,
      'vin': vin,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
