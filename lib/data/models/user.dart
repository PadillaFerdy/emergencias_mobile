// ============================================================
// lib/data/models/user.dart
// Modelo de datos del Usuario
// ============================================================

class User {
  final int id;
  final String nombre;
  final String email;
  final String telefono;
  final String? foto;
  final DateTime createdAt;

  User({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
    this.foto,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nombre: json['nombre'],
      email: json['email'],
      telefono: json['telefono'],
      foto: json['foto'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'foto': foto,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
