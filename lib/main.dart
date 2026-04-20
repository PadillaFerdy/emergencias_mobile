// ============================================================
// main.dart
// PUNTO DE ENTRADA DE LA APLICACIÓN MÓVIL
//
// Plataforma Inteligente de Emergencias Vehiculares
// CU1: Login y Registro de Clientes
// CU5: Gestión de Vehículos (móvil)
// CU7: Reporte de Incidentes (móvil)
// Universidad Autónoma Gabriel René Moreno - SI2 2026
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'config/api_config.dart';
import 'core/services/auth_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/vehicle_service.dart';
import 'core/services/incident_service.dart';
import 'core/services/notification_service.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar servicios
  await StorageService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Dio>(
          create: (_) => Dio(
            BaseOptions(
              connectTimeout: ApiConfig.connectTimeout,
              receiveTimeout: ApiConfig.receiveTimeout,
            ),
          ),
        ),
        Provider<StorageService>(
          create: (_) => StorageService(),
        ),
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        Provider<VehicleService>(
          create: (context) => VehicleService(
            dio: context.read<Dio>(),
            storageService: context.read<StorageService>(),
          ),
        ),
        Provider<IncidentService>(
          create: (context) => IncidentService(
            dio: context.read<Dio>(),
            storageService: context.read<StorageService>(),
          ),
        ),
        Provider<NotificationService>(
          create: (context) => NotificationService(
            dio: context.read<Dio>(),
            storageService: context.read<StorageService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Emergencias Vehiculares',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1976D2),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1976D2),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.system,
        home: FutureBuilder(
          future: _checkAuthStatus(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }
            
            if (snapshot.data == true) {
              return const HomeScreen();
            }
            
            return const LoginScreen();
          },
        ),
      ),
    );
  }

  Future<bool> _checkAuthStatus() async {
    final storage = StorageService();
    final token = await storage.getToken();
    return token != null && token.isNotEmpty;
  }
}
