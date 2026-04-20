import 'package:dio/dio.dart';
import '../../config/api_config.dart';
import './storage_service.dart';

class IncidentService {
  final Dio dio;
  final StorageService storageService;

  IncidentService({required this.dio, required this.storageService});

  // POST /incidentes - Crear nuevo incidente (CU7)
  Future<IncidentModel> createIncident({
    required int vehiculoId,
    required double latitud,
    required double longitud,
    required String descripcion,
    String? tipoIncidente,
    List<EvidenciaModel>? evidencias,
  }) async {
    try {
      print('📤 INICIANDO CREACIÓN DE INCIDENTE');
      
      // Incluir el tipo de incidente en la descripción
      final descriptionWithType = tipoIncidente != null 
          ? 'Tipo: $tipoIncidente\n$descripcion'
          : descripcion;

      final data = {
        'vehiculo_id': vehiculoId,
        'latitud_emergencia': latitud,
        'longitud_emergencia': longitud,
        'descripcion_texto': descriptionWithType,
        'evidencias': evidencias?.map((e) => e.toJson()).toList() ?? [],
      };

      print('   URL: ${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/');
      print('   Vehículo: $vehiculoId');
      print('   Coordenadas: ($latitud, $longitud)');
      print('   Descripción: $descriptionWithType');

      // Obtener token
      final token = await storageService.getToken();
      print('   Token: ${token?.substring(0, 20) ?? "NULL"}...');

      final response = await dio.post(
        '${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print('✅ RESPUESTA: ${response.statusCode}');
      print('   Body: ${response.data}');

      if (response.statusCode == 201) {
        print('   Incidente ID: ${response.data['id_incidente']}');
        print('   Parseando modelo...');
        try {
          final incident = IncidentModel.fromJson(response.data);
          print('   ✅ Modelo parseado exitosamente');
          return incident;
        } catch (parseError) {
          print('   ❌ ERROR AL PARSEAR: $parseError');
          print('   JSON recibido completo: ${response.data}');
          // Crear un modelo dummy para no fallar
          throw Exception('Error al parsear respuesta del servidor: $parseError\n\nRespuesta recibida: ${response.data}');
        }
      }
      
      print('❌ Status no esperado: ${response.statusCode}');
      throw Exception('Error: Status ${response.statusCode}');
      
    } on DioException catch (e) {
      print('❌ DioException: ${e.message}');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Response: ${e.response?.data}');
      
      if (e.response?.statusCode == 403) {
        throw Exception('Vehículo no válido o no te pertenece');
      }
      
      throw Exception('Error de conexión: ${e.message}');
      
    } catch (e) {
      print('❌ Error genérico: $e');
      print('   Stack: ${StackTrace.current}');
      throw Exception('Error inesperado: $e');
    }
  }

  // GET /incidentes/mi-historial - Listar mis incidentes (Cliente)
  Future<List<IncidentModel>> getMyIncidents() async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/mi-historial',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => IncidentModel.fromJson(json)).toList();
      }
      throw Exception('Error al obtener mis incidentes');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // GET /incidentes/pendientes - Listar incidentes pendientes
  Future<List<IncidentModel>> getPendingIncidents() async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/pendientes',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => IncidentModel.fromJson(json)).toList();
      }
      throw Exception('Error al obtener incidentes');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // GET /incidentes/{id}/monitoreo - Monitorear incidente en tiempo real (CU9)
  Future<MonitoreoModel> monitorearIncidente(int incidenteId) async {
    try {
      final response = await dio.get(
        '${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/$incidenteId/monitoreo',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode == 200) {
        return MonitoreoModel.fromJson(response.data);
      }
      throw Exception('Incidente no encontrado');
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // PUT /incidentes/{id}/estado - Actualizar estado (CU12)
  Future<void> updateIncidentStatus({
    required int incidenteId,
    required String estadoEnum,
    String? comentario,
  }) async {
    try {
      final data = {
        'estado_enum': estadoEnum,
        'comentario': comentario,
      };

      final response = await dio.put(
        '${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/$incidenteId/estado',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Error al actualizar estado');
      }
    } on DioException catch (e) {
      throw Exception('Error: ${e.message}');
    }
  }

  // POST /incidentes/{id}/asignar - Asignar técnico a incidente (CU11)
  Future<void> assignTechnicianToIncident({
    required int incidenteId,
    required int tecnicoId,
  }) async {
    try {
      print('🔧 ASIGNANDO TÉCNICO #$tecnicoId AL INCIDENTE #$incidenteId');
      
      final data = {
        'tecnico_id': tecnicoId,
      };

      final response = await dio.post(
        '${ApiConfig.backendUrl}${ApiConfig.incidentesEndpoint}/$incidenteId/asignar',
        data: data,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      print('✅ RESPUESTA ASIGNACIÓN: ${response.statusCode}');
      print('   Body: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('   ✅ Técnico asignado correctamente');
      } else {
        throw Exception('Error al asignar técnico: ${response.data["detail"] ?? response.data}');
      }
    } on DioException catch (e) {
      print('❌ DioException: ${e.message}');
      print('   Status: ${e.response?.statusCode}');
      print('   Response: ${e.response?.data}');
      throw Exception('Error al asignar técnico: ${e.response?.data["detail"] ?? e.message}');
    } catch (e) {
      print('❌ Error: $e');
      throw Exception('Error inesperado: $e');
    }
  }

  // GET /tecnicos/taller/{id} - Obtener técnicos disponibles de un taller
  Future<List<TecnicoModel>> getTecnicosDisponibles(int tallerId) async {
    try {
      print('📋 OBTENIENDO TÉCNICOS DEL TALLER #$tallerId');
      
      final response = await dio.get(
        '${ApiConfig.backendUrl}/tecnicos/taller/$tallerId',
        options: Options(
          headers: {
            'Authorization': 'Bearer ${await storageService.getToken()}',
          },
        ),
      );

      print('✅ RESPUESTA: ${response.statusCode}');

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        final tecnicos = data.map((json) => TecnicoModel.fromJson(json)).toList();
        print('   Técnicos encontrados: ${tecnicos.length}');
        return tecnicos;
      }
      throw Exception('Error al obtener técnicos');
    } on DioException catch (e) {
      print('❌ Error: ${e.message}');
      throw Exception('Error: ${e.message}');
    }
  }

  // GET /asignaciones/mis-incidentes - Obtener mis asignaciones (para técnicos)
  Future<List<IncidentModel>> getMyAssignments() async {
    try {
      print('📋 OBTENIENDO MIS ASIGNACIONES');
      
      final token = await storageService.getToken();
      final response = await dio.get(
        '${ApiConfig.backendUrl}/asignaciones/mis-incidentes',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print('✅ RESPUESTA: ${response.statusCode}');

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        final incidents = data.map((json) => IncidentModel.fromJson(json)).toList();
        print('   Asignaciones encontradas: ${incidents.length}');
        return incidents;
      }
      throw Exception('Error al obtener asignaciones');
    } on DioException catch (e) {
      print('❌ Error: ${e.message}');
      throw Exception('Error: ${e.message}');
    }
  }
}

// Modelo de datos para Incidente
class IncidentModel {
  final int idIncidente;
  final int clienteId;
  final int vehiculoId;
  final int? tecnicoId;
  final String estadoEnum;
  final String prioridadEnum;
  final String? descripcionTexto;
  final double latitudEmergencia;
  final double longitudEmergencia;
  final DateTime fechaCreacion;
  final List<EvidenciaModel> evidencias;

  IncidentModel({
    required this.idIncidente,
    required this.clienteId,
    required this.vehiculoId,
    this.tecnicoId,
    required this.estadoEnum,
    required this.prioridadEnum,
    this.descripcionTexto,
    required this.latitudEmergencia,
    required this.longitudEmergencia,
    required this.fechaCreacion,
    this.evidencias = const [],
  });

  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    try {
      // Debug: log the incoming json
      print('📥 PARSING JSON: $json');
      
      return IncidentModel(
        idIncidente: _parseInt(json['id_incidente']),
        clienteId: _parseInt(json['cliente_id']),
        vehiculoId: _parseInt(json['vehiculo_id']),
        tecnicoId: json['tecnico_id'] != null ? _parseInt(json['tecnico_id']) : null,
        estadoEnum: json['estado_enum']?.toString() ?? 'pendiente',
        prioridadEnum: json['prioridad_enum']?.toString() ?? 'incierto',
        descripcionTexto: json['descripcion_texto']?.toString(),
        latitudEmergencia: _parseDouble(json['latitud_emergencia']),
        longitudEmergencia: _parseDouble(json['longitud_emergencia']),
        fechaCreacion: _parseDateTime(json['fecha_creacion_timestamp']),
        evidencias: (json['evidencias'] as List<dynamic>?)
                ?.map((e) => EvidenciaModel.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
    } catch (e) {
      print('❌ ERROR PARSING INCIDENTE: $e');
      print('JSON recibido: $json');
      rethrow;
    }
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.parse(value.toString());
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.parse(value.toString());
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.parse(value.toString());
  }
}

// Modelo de datos para Evidencia
class EvidenciaModel {
  final int? idEvidencia;
  final String tipoEnum;
  final String urlRecurso;
  final String? clasificacionIA;
  final double? nivelConfianza;

  EvidenciaModel({
    this.idEvidencia,
    required this.tipoEnum,
    required this.urlRecurso,
    this.clasificacionIA,
    this.nivelConfianza,
  });

  factory EvidenciaModel.fromJson(Map<String, dynamic> json) {
    try {
      return EvidenciaModel(
        idEvidencia: json['id_evidencia'] != null ? int.parse(json['id_evidencia'].toString()) : null,
        tipoEnum: json['tipo_enum']?.toString() ?? 'texto',
        urlRecurso: json['url_recurso']?.toString() ?? '',
        clasificacionIA: json['clasificacion_ia_texto']?.toString(),
        nivelConfianza: (json['nivel_confianza'] as num?)?.toDouble(),
      );
    } catch (e) {
      print('❌ ERROR PARSING EVIDENCIA: $e');
      print('JSON recibido: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo_enum': tipoEnum,
      'url_recurso': urlRecurso,
    };
  }
}

// Modelo para monitoreo en tiempo real
class MonitoreoModel {
  final int idIncidente;
  final String estadoActual;
  final String prioridad;
  final TecnicoAsignadoModel? tecnicoAsignado;
  final String? tallerResponsable;

  MonitoreoModel({
    required this.idIncidente,
    required this.estadoActual,
    required this.prioridad,
    this.tecnicoAsignado,
    this.tallerResponsable,
  });

  factory MonitoreoModel.fromJson(Map<String, dynamic> json) {
    return MonitoreoModel(
      idIncidente: json['id_incidente'],
      estadoActual: json['estado_actual'],
      prioridad: json['prioridad'],
      tecnicoAsignado: json['tecnico_asignado'] != null
          ? TecnicoAsignadoModel.fromJson(json['tecnico_asignado'])
          : null,
      tallerResponsable: json['taller_responsable'],
    );
  }
}

// Modelo para técnico asignado
class TecnicoAsignadoModel {
  final String nombre;
  final String? especialidad;

  TecnicoAsignadoModel({
    required this.nombre,
    this.especialidad,
  });

  factory TecnicoAsignadoModel.fromJson(Map<String, dynamic> json) {
    return TecnicoAsignadoModel(
      nombre: json['nombre'],
      especialidad: json['especialidad'],
    );
  }
}

// Modelo para Técnico disponible
class TecnicoModel {
  final int idTecnico;
  final int tallerId;
  final int usuarioId;
  final String nombre;
  final String especialidad;
  final bool disponible;

  TecnicoModel({
    required this.idTecnico,
    required this.tallerId,
    required this.usuarioId,
    required this.nombre,
    required this.especialidad,
    required this.disponible,
  });

  factory TecnicoModel.fromJson(Map<String, dynamic> json) {
    try {
      return TecnicoModel(
        idTecnico: json['id_tecnico'] is int ? json['id_tecnico'] : int.parse(json['id_tecnico'].toString()),
        tallerId: json['taller_id'] is int ? json['taller_id'] : int.parse(json['taller_id'].toString()),
        usuarioId: json['usuario_id'] is int ? json['usuario_id'] : int.parse(json['usuario_id'].toString()),
        nombre: json['nombre']?.toString() ?? 'Sin nombre',
        especialidad: json['especialidad']?.toString() ?? 'General',
        disponible: json['disponible_boolean'] ?? false,
      );
    } catch (e) {
      print('❌ ERROR PARSING TÉCNICO: $e');
      print('JSON: $json');
      rethrow;
    }
  }
}
