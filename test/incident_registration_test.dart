import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:emergencias_mobile/config/api_config.dart';
import 'package:emergencias_mobile/core/services/incident_service.dart';
import 'package:emergencias_mobile/core/services/storage_service.dart';
import 'package:emergencias_mobile/core/services/vehicle_service.dart';
import 'package:emergencias_mobile/core/services/auth_service.dart';

void main() {
  group('🧪 Test de Registro de Incidentes desde Flutter', () {
    late Dio dio;
    late StorageService storageService;
    late AuthService authService;
    late VehicleService vehicleService;
    late IncidentService incidentService;

    setUp(() async {
      // Inicializar StorageService
      await StorageService.initialize();
      
      // Crear Dio con configuración
      dio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.backendUrl,
          connectTimeout: ApiConfig.connectTimeout,
          receiveTimeout: ApiConfig.receiveTimeout,
        ),
      );

      // Inicializar servicios
      storageService = StorageService();
      authService = AuthService();
      vehicleService = VehicleService(dio: dio, storageService: storageService);
      incidentService = IncidentService(dio: dio, storageService: storageService);
    });

    test('📍 PASO 1: Hacer login', () async {
      print('\n========== PASO 1: LOGIN ==========');
      print('Intentando login con: cliente@emergencias.com');

      try {
        final response = await authService.login(
          email: 'cliente@emergencias.com',
          password: 'Cliente123!',
        );

        print('✅ Login exitoso');
        print('   Token: ${response.token.substring(0, 20)}...');
        print('   Usuario: ${response.nombre}');
        print('   ID Usuario: ${response.usuarioId}');

        // Guardar token para siguientes pruebas
        await storageService.saveToken(response.token);
        await storageService.saveUserData(
          userId: response.usuarioId,
          nombre: response.nombre,
          email: response.email,
          rol: response.rol,
        );

        expect(response.token, isNotEmpty);
        expect(response.usuarioId, isNotNull);
      } catch (e) {
        print('❌ Error en login: $e');
        fail('Login fallido: $e');
      }
    });

    test('📍 PASO 2: Obtener vehículos del usuario', () async {
      print('\n========== PASO 2: OBTENER VEHÍCULOS ==========');

      try {
        // Primero hacer login
        final loginResponse = await authService.login(
          email: 'cliente@emergencias.com',
          password: 'Cliente123!',
        );
        await storageService.saveToken(loginResponse.token);

        // Obtener vehículos
        final vehicles = await vehicleService.getMyVehicles();

        print('✅ Vehículos obtenidos: ${vehicles.length}');
        for (var vehicle in vehicles) {
          print('   - ${vehicle.placa} | ${vehicle.marca} ${vehicle.modelo}');
        }

        expect(vehicles, isNotEmpty);
      } catch (e) {
        print('❌ Error obteniendo vehículos: $e');
        fail('No se pudieron obtener vehículos: $e');
      }
    });

    test('📍 PASO 3: Registrar incidente', () async {
      print('\n========== PASO 3: REGISTRAR INCIDENTE ==========');

      try {
        // Login
        final loginResponse = await authService.login(
          email: 'cliente@emergencias.com',
          password: 'Cliente123!',
        );
        await storageService.saveToken(loginResponse.token);

        // Obtener primer vehículo
        final vehicles = await vehicleService.getMyVehicles();
        expect(vehicles, isNotEmpty, reason: 'No hay vehículos disponibles');

        final vehicleId = vehicles.first.idVehiculo;
        print('Usando vehículo ID: $vehicleId');

        // Registrar incidente
        print('Registrando incidente...');
        final incident = await incidentService.createIncident(
          vehiculoId: vehicleId,
          latitud: -17.8252,
          longitud: -63.1584,
          descripcion: 'Test desde Flutter: Avería en el motor',
          tipoIncidente: 'avería',
        );

        print('✅ INCIDENTE REGISTRADO EXITOSAMENTE');
        print('   ID del incidente: ${incident.idIncidente}');
        print('   Estado: ${incident.estadoEnum}');
        print('   Prioridad: ${incident.prioridadEnum}');
        print('   Descripción: ${incident.descripcionTexto}');
        print('   Coordenadas: ${incident.latitudEmergencia}, ${incident.longitudEmergencia}');

        expect(incident.idIncidente, isNotNull);
        expect(incident.idIncidente, greaterThan(0));
      } catch (e) {
        print('❌ Error registrando incidente: $e');
        fail('No se pudo registrar incidente: $e');
      }
    });

    test('📍 PASO 4: Obtener incidentes pendientes', () async {
      print('\n========== PASO 4: OBTENER INCIDENTES PENDIENTES ==========');

      try {
        // Login
        final loginResponse = await authService.login(
          email: 'cliente@emergencias.com',
          password: 'Cliente123!',
        );
        await storageService.saveToken(loginResponse.token);

        // Obtener incidentes pendientes
        final incidents = await incidentService.getPendingIncidents();

        print('✅ Incidentes pendientes obtenidos: ${incidents.length}');
        print('   Mostrando últimos 5:');
        for (var i = 0; i < (incidents.length > 5 ? 5 : incidents.length); i++) {
          final inc = incidents[i];
          print('   [$i] ID: ${inc.idIncidente} | Estado: ${inc.estadoEnum} | Prioridad: ${inc.prioridadEnum}');
        }

        expect(incidents, isNotEmpty);
      } catch (e) {
        print('❌ Error obteniendo pendientes: $e');
        fail('No se pudieron obtener incidentes: $e');
      }
    });

    test('📍 FLUJO COMPLETO: Login → Crear Incidente → Verificar', () async {
      print('\n========== FLUJO COMPLETO ==========');

      try {
        // 1. Login
        print('\n1️⃣ Haciendo login...');
        final loginResponse = await authService.login(
          email: 'cliente@emergencias.com',
          password: 'Cliente123!',
        );
        await storageService.saveToken(loginResponse.token);
        print('   ✅ Login exitoso');

        // 2. Obtener vehículos
        print('\n2️⃣ Obteniendo vehículos...');
        final vehicles = await vehicleService.getMyVehicles();
        expect(vehicles, isNotEmpty);
        final vehicleId = vehicles.first.idVehiculo;
        print('   ✅ Vehículo seleccionado: ${vehicles.first.placa}');

        // 3. Registrar incidente
        print('\n3️⃣ Registrando incidente...');
        final incident = await incidentService.createIncident(
          vehiculoId: vehicleId,
          latitud: -17.8252,
          longitud: -63.1584,
          descripcion: 'Test completo: Problema eléctrico',
          tipoIncidente: 'falla_mecánica',
        );
        print('   ✅ Incidente creado: #${incident.idIncidente}');

        // 4. Verificar en la lista de pendientes
        print('\n4️⃣ Verificando en incidentes pendientes...');
        final pendingIncidents = await incidentService.getPendingIncidents();
        final found = pendingIncidents.any(
          (inc) => inc.idIncidente == incident.idIncidente,
        );
        expect(found, true, reason: 'Incidente no encontrado en pendientes');
        print('   ✅ Incidente encontrado en la lista');

        print('\n✅ FLUJO COMPLETO EXITOSO');
      } catch (e) {
        print('\n❌ Error en flujo completo: $e');
        fail('Flujo fallido: $e');
      }
    });
  });
}
