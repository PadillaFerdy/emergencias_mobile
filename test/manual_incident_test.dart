// ============================================================
// test/manual_incident_test.dart
// Test Manual para Reportar Incidente
// ============================================================

import 'package:dio/dio.dart';
import 'package:emergencias_mobile/config/api_config.dart';
import 'package:emergencias_mobile/core/services/storage_service.dart';
import 'package:emergencias_mobile/core/services/auth_service.dart';
import 'package:emergencias_mobile/core/services/incident_service.dart';

void main() async {
  print('\n' + '=' * 70);
  print('🧪 TEST MANUAL: REPORTAR INCIDENTE DESDE FLUTTER');
  print('=' * 70);

  try {
    // 1. Inicializar Storage
    print('\n1️⃣ INICIALIZANDO STORAGE...');
    await StorageService.initialize();
    print('✅ Storage inicializado');

    // 2. Crear servicios
    print('\n2️⃣ CREANDO SERVICIOS...');
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.backendUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
      ),
    );
    final storageService = StorageService();
    final authService = AuthService();
    final incidentService = IncidentService(dio: dio, storageService: storageService);
    print('✅ Servicios creados');

    // 3. Login
    print('\n3️⃣ HACIENDO LOGIN...');
    final loginResp = await authService.login(
      email: 'cliente@emergencias.com',
      password: 'Cliente123!',
    );
    await storageService.saveToken(loginResp.token);
    print('✅ Login exitoso: ${loginResp.nombre}');

    // 4. Reportar Incidente
    print('\n4️⃣ REPORTANDO INCIDENTE...');
    print('   Vehículo: 2');
    print('   Latitud: -17.8252');
    print('   Longitud: -63.1584');
    print('   Descripción: Test desde Flutter');
    print('   Tipo: avería');

    final incident = await incidentService.createIncident(
      vehiculoId: 2,
      latitud: -17.8252,
      longitud: -63.1584,
      descripcion: 'Test desde Flutter',
      tipoIncidente: 'avería',
    );

    print('\n✅ ÉXITO:');
    print('   ID: ${incident.idIncidente}');
    print('   Estado: ${incident.estadoEnum}');
    print('   Prioridad: ${incident.prioridadEnum}');

  } catch (e) {
    print('\n❌ ERROR: $e');
    print('   Type: ${e.runtimeType}');
  }

  print('\n' + '=' * 70);
}
