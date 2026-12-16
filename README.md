# 🏔️ RESCATE ANDINO
### Sistema inteligente de monitoreo y asistencia para actividades de montaña

<p align="center">
  <strong>Tecnología para proteger cada ascenso.</strong>
</p>

<p align="center">
  Aplicación multiplataforma desarrollada con Flutter y Dart, con integración de Supabase, monitoreo de movimiento, detección experimental de caídas y seguimiento GPS.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Framework-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-Language-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Supabase-Backend-3FCF8E?logo=supabase&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Web-success" />
  <img src="https://img.shields.io/badge/Status-In%20Development-orange" />
</p>

---

## 📌 Descripción

**Rescate Andino** es un proyecto académico de desarrollo móvil enfocado en la seguridad durante actividades de montañismo y senderismo.

Su objetivo es ofrecer una herramienta tecnológica que permita monitorear la actividad de un andinista, detectar posibles eventos de caída mediante los sensores del dispositivo y facilitar la comunicación de emergencias con un perfil de rescatista.

La aplicación contempla dos perfiles principales:

- **Andinista:** monitoreo de movimiento, seguimiento de ubicación y activación de alertas.
- **Rescatista:** supervisión de alertas y gestión de situaciones de emergencia.

El proyecto utiliza una arquitectura basada en Flutter y servicios de backend con Supabase para evolucionar desde una demostración local hacia una aplicación con información compartida.

## 🎯 Objetivos del proyecto

- Desarrollar una aplicación multiplataforma para actividades de montaña.
- Implementar monitoreo de movimiento mediante el acelerómetro.
- Detectar patrones compatibles con posibles caídas.
- Incorporar un mecanismo de confirmación de seguridad.
- Implementar seguimiento GPS.
- Almacenar y consultar información mediante Supabase.
- Facilitar la comunicación entre los perfiles de andinista y rescatista.

## ✨ Funcionalidades

### 🧗 Perfil Andinista

- Selección de perfil sin registro ni inicio de sesión.
- Identidad fija para demostración.
- Lectura del acelerómetro del dispositivo.
- Modo de simulación de caídas.
- Detección experimental de caída libre e impacto.
- Cuenta regresiva de seguridad de 20 segundos.
- Confirmación de estado mediante la acción «ESTOY BIEN».
- Activación de una alerta cuando finaliza la cuenta regresiva sin confirmación.
- Seguimiento GPS con actualización periódica.
- Visualización del estado del sensor y de la ubicación.

### 🛟 Perfil Rescatista

- Acceso mediante perfil fijo de demostración.
- Interfaz de supervisión de seguridad.
- Visualización del estado de las alertas.
- Historial de eventos disponible en la aplicación.
- Acción para restablecer una emergencia.

### ☁️ Backend y almacenamiento

La integración contempla Supabase como servicio backend.

Tablas utilizadas:

| Tabla | Responsabilidad |
|---|---|
| `participants` | Participantes y roles |
| `emergencies` | Registro y estado de emergencias |
| `locations` | Coordenadas y registros GPS |
| `messages` | Estructura para mensajes entre participantes |

La conexión y los servicios de participantes y emergencias están implementados. La sincronización integral entre dispositivos y los módulos restantes continúan en desarrollo.

## 🧰 Tecnologías utilizadas

| Tecnología | Aplicación |
|---|---|
| Flutter | Desarrollo multiplataforma |
| Dart | Lenguaje de programación |
| Supabase | Backend y base de datos |
| PostgreSQL | Almacenamiento relacional |
| Supabase Realtime | Infraestructura prevista para sincronización |
| Geolocator | Servicios de ubicación GPS |
| Sensors Plus | Lectura del acelerómetro |
| Flutter Test | Pruebas automatizadas |
| Git y GitHub | Control de versiones |

## 🏗️ Arquitectura del proyecto

El proyecto utiliza una organización por responsabilidades para separar la interfaz, la lógica de negocio y los servicios externos.

```text
rescate_andino/
│
├── android/
├── ios/
├── linux/
├── macos/
├── web/
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── controllers/
│   │   └── fall_controller.dart
│   │
│   ├── core/
│   │   ├── supabase_config.dart
│   │   └── theme/
│   │       └── app_theme.dart
│   │
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── climber_screen.dart
│   │   └── rescuer_screen.dart
│   │
│   └── services/
│       ├── sensor_service.dart
│       ├── location_service.dart
│       ├── participant_service.dart
│       └── emergency_service.dart
│
├── test/
│   ├── fall_controller_test.dart
│   └── widget_test.dart
│
├── pubspec.yaml
└── README.md
```

## ⚙️ Instalación y configuración

### Requisitos

Antes de ejecutar el proyecto, asegúrate de tener instalado:

- Flutter SDK.
- Dart SDK.
- Android Studio y Android SDK para compilaciones Android.
- Google Chrome para pruebas web.
- Git.
- Una cuenta de Supabase para configurar el backend.

### 1. Clonar el repositorio

```bash
git clone https://github.com/Dilanbkr7/Prueba-2.git
```

### 2. Entrar al proyecto

```bash
cd Prueba-2
```

### 3. Instalar dependencias

```bash
flutter pub get
```

### 4. Configurar Supabase

Abre:

```text
lib/core/supabase_config.dart
```

Configura la URL del proyecto y su clave publicable de Supabase.

No publiques claves secretas, service role keys ni credenciales administrativas.

La demostración actual utiliza identidades fijas:

| Participante | Identificador |
|---|---|
| Andinista Demo | `11111111-1111-4111-8111-111111111111` |
| Rescatista Demo | `22222222-2222-4222-8222-222222222222` |

Las tablas y columnas correspondientes deben existir en Supabase para que funcionen los servicios conectados.

### 5. Ejecutar en Chrome

```bash
flutter config --enable-web
flutter run -d chrome
```

### 6. Ejecutar en Android

Con un dispositivo o emulador Android disponible:

```bash
flutter devices
flutter run
```

## 📱 Generar APK

Para generar una versión de lanzamiento para Android:

```bash
flutter build apk --release
```

El archivo generado estará en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Para generar APK separados por arquitectura:

```bash
flutter build apk --release --split-per-abi
```

## 🧪 Pruebas

El proyecto incluye pruebas automatizadas para verificar los comportamientos principales del controlador de caídas.

Ejecutar todas las pruebas:

```bash
flutter test
```

Analizar el proyecto:

```bash
flutter analyze
```

Comprobar las dependencias:

```bash
flutter pub get
```

Las pruebas actuales cubren el estado inicial, la simulación de caída, la cuenta regresiva, la confirmación de seguridad y el restablecimiento de emergencias.

## 🚧 Estado del desarrollo

Rescate Andino continúa en desarrollo.

| Módulo | Estado |
|---|---|
| Interfaz principal | Implementada |
| Selección de roles | Implementada |
| Controlador de caídas | Implementado |
| Simulación de caídas | Implementada |
| Cuenta regresiva | Implementada |
| Sensor acelerómetro | Implementado |
| Seguimiento GPS local | Implementado |
| Configuración de Supabase | Implementada |
| Servicios de participantes | Implementados |
| Servicio de emergencias | Implementado |
| Sincronización entre dispositivos | Pendiente de validación integral |
| Persistencia de ubicaciones GPS | Pendiente |
| Mapa compartido | Pendiente |
| Chat en tiempo real | Pendiente |
| Integración meteorológica | Pendiente |
| Validación integral en dispositivos físicos | Pendiente |

## 🔐 Consideraciones de seguridad

Esta versión está diseñada como una demostración académica con identidades predefinidas y sin autenticación de usuarios.

Las políticas abiertas de Supabase utilizadas para las pruebas permiten operaciones sobre los registros de demostración. Por tanto:

- No utilizar datos personales reales.
- No almacenar ubicaciones sensibles.
- No utilizar las credenciales administrativas en el cliente.
- No desplegar las políticas abiertas en producción.
- No considerar las alertas como un mecanismo certificado de emergencia.

La detección de caídas es experimental y puede producir falsos positivos o no detectar determinados incidentes.

**Rescate Andino no sustituye los protocolos oficiales de rescate, los equipos de seguridad ni los sistemas profesionales de emergencia.**

## 🗺️ Próximas mejoras

- Sincronización de emergencias en tiempo real.
- Compartición de coordenadas entre participantes.
- Mapa interactivo para el rescatista.
- Chat de comunicación.
- Información meteorológica.
- Historial persistente de eventos.
- Mejoras en la precisión de detección.
- Autenticación y políticas de seguridad para una futura versión de producción.

## 👨‍💻 Autor

**Dilan Obando**

Desarrollo de software · Flutter · Dart · Backend

GitHub: [@Dilanbkr7](https://github.com/Dilanbkr7)

## 📄 Licencia

Proyecto desarrollado con fines académicos y educativos.

---

<p align="center">
  <strong>RESCATE ANDINO</strong><br/>
  Tecnología para proteger cada ascenso. 🏔️
</p>
