// ============================================================
// lib/data/models/incident.dart
// Modelo de datos del Incidente
// ============================================================

class Incident {
  final int id;
  final int usuarioId;
  final int vehiculoId;
  final String tipo; // Avería, Accidente, Falla Mecánica, etc.
  final String descripcion;
  final String ubicacion;
  final String estado; // Pendiente, En Proceso, Resuelto
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final int? tecnicoId;

  Incident({
    required this.id,
    required this.usuarioId,
    required this.vehiculoId,
    required this.tipo,
    required this.descripcion,
    required this.ubicacion,
    required this.estado,
    required this.createdAt,
    this.resolvedAt,
    this.tecnicoId,
  });

  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      id: json['id'],
      usuarioId: json['usuario_id'],
      vehiculoId: json['vehiculo_id'],
      tipo: json['tipo'],
      descripcion: json['descripcion'],
      ubicacion: json['ubicacion'],
      estado: json['estado'],
      createdAt: DateTime.parse(json['created_at']),
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
      tecnicoId: json['tecnico_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'vehiculo_id': vehiculoId,
      'tipo': tipo,
      'descripcion': descripcion,
      'ubicacion': ubicacion,
      'estado': estado,
      'created_at': createdAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'tecnico_id': tecnicoId,
    };
  }
}
