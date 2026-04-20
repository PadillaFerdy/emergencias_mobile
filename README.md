Emergencias Vehiculares – Aplicación Móvil
Descripción

Aplicación móvil desarrollada en Flutter para la gestión de emergencias vehiculares. Permite autenticación de usuarios, administración de vehículos y reporte de incidentes en tiempo real mediante integración con un backend en FastAPI.

Funcionalidades

Autenticación

Inicio de sesión y registro
Validación de credenciales
Gestión segura de tokens JWT

Gestión de Vehículos

Registro, edición y eliminación
Listado de vehículos asociados al usuario

Reporte de Incidentes

Creación de reportes de emergencia
Selección de tipo de incidente
Envío de ubicación y descripción
Arquitectura del Proyecto
lib/
├── main.dart
├── config/
├── core/services/
├── data/models/
├── data/repositories/
└── presentation/screens/

Estructura organizada por capas: configuración, servicios, datos y presentación.

Requisitos
Flutter 3.x
Dart 3.x
Android SDK o Xcode
Instalación
git clone <repo-url>
cd emergencias-mobile
flutter pub get
flutter run

Configurar la URL del backend en:

lib/config/api_config.dart
Tecnologías Principales
Flutter
Provider / BLoC
Dio
Shared Preferences
Seguridad
Manejo seguro de sesión
Persistencia protegida de tokens
Validación de formularios
Uso de HTTPS en producción
Build
flutter build apk --release
flutter build appbundle --release
flutter build ios --release
Información

Proyecto académico – SI2 2026
Universidad Autónoma Gabriel René Moreno# Emergencias Vehiculares – Aplicación Móvil

## Descripción

Aplicación móvil desarrollada en Flutter para la gestión de emergencias vehiculares. Permite la autenticación de usuarios, administración de vehículos y reporte de incidentes en tiempo real mediante integración con un backend en FastAPI.

---

## Funcionalidades

### Autenticación
- Inicio de sesión
- Registro de usuarios
- Validación de credenciales
- Gestión segura de tokens JWT

### Gestión de Vehículos
- Registro de vehículos
- Edición de información
- Eliminación
- Listado de vehículos asociados al usuario

### Reporte de Incidentes
- Creación de reportes de emergencia
- Selección del tipo de incidente
- Envío de ubicación y descripción

---

## Arquitectura del Proyecto


lib/
├── main.dart
├── config/
├── core/services/
├── data/models/
├── data/repositories/
└── presentation/screens/


Estructura organizada por capas: configuración, servicios, datos y presentación.

---

## Requisitos

- Flutter 3.x
- Dart 3.x
- Android SDK o Xcode
