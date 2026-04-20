# Emergencias Vehiculares - Aplicación Móvil

## 📱 Descripción

Aplicación móvil Flutter para la plataforma inteligente de emergencias vehiculares. Permite a los usuarios registrarse, gestionar sus vehículos y reportar incidentes de emergencia en tiempo real.

## ✨ Características

### CU1: Autenticación
- ✅ Login de usuarios existentes
- ✅ Registro de nuevos clientes
- ✅ Validación de email y contraseña
- ✅ Almacenamiento seguro de tokens JWT

### CU5: Gestión de Vehículos
- ✅ Listar vehículos registrados
- ✅ Agregar nuevos vehículos
- ✅ Editar información de vehículos
- ✅ Eliminar vehículos

### CU7: Reporte de Incidentes
- ✅ Reportar emergencias vehiculares
- ✅ Especificar tipo de incidente
- ✅ Proporcionar ubicación y descripción
- ✅ Notificaciones en tiempo real

## 🏗️ Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada
├── config/
│   └── api_config.dart               # Configuración de API
├── core/
│   └── services/
│       ├── auth_service.dart         # Servicio de autenticación
│       └── storage_service.dart      # Almacenamiento local
├── data/
│   ├── models/                       # Modelos de datos
│   └── repositories/                 # Repositorios
└── presentation/
    └── screens/
        ├── splash_screen.dart
        ├── login_screen.dart
        ├── register_screen.dart
        ├── home_screen.dart
        ├── vehicles_screen.dart
        └── incidents_screen.dart
```

## 🔧 Instalación

### Requisitos
- Flutter 3.0+
- Dart 3.0+
- Android SDK (para dispositivos Android)
- Xcode (para dispositivos iOS)

### Pasos

1. **Clonar el repositorio**
```bash
git clone <repo-url>
cd emergencias-mobile
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar el servidor backend**

Editar `lib/config/api_config.dart`:

```dart
// Para desarrollo local:
// Android Emulator: 10.0.2.2:8000
// iOS Simulator: 127.0.0.1:8000
// Dispositivo físico: <IP-DEL-SERVIDOR>:8000

static const String backendUrl = 'http://192.168.1.100:8000';
```

4. **Ejecutar la aplicación**

```bash
# Ejecutar en dispositivo conectado
flutter run

# Ejecutar en emulador específico
flutter run -d <device-id>

# Ejecutar en release
flutter run --release
```

## 📦 Dependencias Principales

- **Provider**: State management
- **Dio**: HTTP client
- **Shared Preferences**: Almacenamiento local
- **Flutter BLoC**: Gestión de estado avanzada

## 🔐 Seguridad

- ✅ Almacenamiento seguro de tokens JWT
- ✅ HTTPS en producción
- ✅ Validación de formularios
- ✅ Manejo seguro de sesiones

## 🌐 Conexión con Backend

La aplicación se conecta con el backend FastAPI en:
- **Base URL**: `http://localhost:8000` (desarrollo)
- **Endpoints disponibles**:
  - `/auth/login` - Login
  - `/auth/register` - Registro
  - `/usuarios` - Gestión de usuarios
  - `/vehiculos` - Gestión de vehículos
  - `/incidentes` - Gestión de incidentes

## 📝 Variables de Entorno

Crear archivo `.env` (si es necesario):

```env
BACKEND_URL=http://192.168.1.100:8000
```

## 🧪 Testing

```bash
flutter test
```

## 📱 Emuladores

### Android Emulator
```bash
flutter emulators --launch Pixel_4_API_30
```

### iOS Simulator
```bash
open -a Simulator
flutter run
```

## 🚀 Deployment

### Android
```bash
flutter build apk --release
# o
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 📚 Documentación

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Backend API Documentation](../emergencias-backend/README.md)

## 🤝 Contribución

1. Crear una rama para tu feature (`git checkout -b feature/AmazingFeature`)
2. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
3. Push a la rama (`git push origin feature/AmazingFeature`)
4. Abrir un Pull Request

## 👨‍💼 Autores

- Grupo 25 - SI2 2026
- Universidad Autónoma Gabriel René Moreno (UAGRM)

## 📄 Licencia

Este proyecto está bajo licencia MIT.

## ⚠️ Nota Importante

Esta es una aplicación en desarrollo para propósitos educativos. 

**Para conectar con el servidor local:**
- En Android Emulator: usar `10.0.2.2` en lugar de `localhost`
- En iOS Simulator: usar `127.0.0.1`
- En dispositivo físico: usar la IP real de la máquina servidor
