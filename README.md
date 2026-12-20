# Type Fast

[![Flutter](https://img.shields.io/badge/Flutter-3.41-blue?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-green.svg)](LICENSE.md)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)](#)
[![Tests](https://img.shields.io/badge/tests-291%20passing-brightgreen)](#tests)

**Type Fast** es un juego multijugador de mecanografía y traducción en tiempo real hecho con Flutter. Reta a tus amigos —o a cualquiera en una sala pública— a escribir rápido y traducir mejor, y mide quién teclea con más velocidad y precisión.

No es un test de mecanografía convencional: es un juego con salas, códigos de invitación, modo sin conexión por red local, historial de partidas, estadísticas y economía de recompensas, corriendo sobre Firebase en tiempo real.

## Modos de juego

Tres modos, todos jugables en línea contra un rival, en práctica individual o por red local:

| Modo | Descripción |
|---|---|
| **Contrarreloj (Sprint)** | Las palabras caen por la pantalla y hay que teclearlas antes de que lleguen abajo. Compite por WPM (palabras por minuto) y precisión contra el progreso de tu rival en vivo. Banco de palabras en español de más de 2.000 entradas. |
| **Duelo (Traducción)** | Aparece una palabra en español o inglés y hay que escribir su traducción antes que tu oponente. Soporta múltiples respuestas válidas por palabra (sinónimos) y categorías gramaticales (verbos, sustantivos, adjetivos), con diccionarios ES-EN y EN-ES empaquetados. |
| **Basta** | Una ruleta de letras sincronizada entre dispositivos fija la letra de la ronda; cada jugador completa categorías (animal, comida, nombre, país o ciudad...) hasta parar el reloj. Puntúa por palabras únicas y compartidas, con fase de corrección y veto mayoritario sobre las palabras inválidas. |

## Funcionalidades

**Multijugador en línea**
- Salas públicas o privadas con código de invitación, sincronizadas por Firebase Realtime Database.
- Recuperación de sala: si el host pierde la conexión de forma breve, se le ofrece reanudar la partida al reabrir la app. Limpieza automática de salas obsoletas.
- Sincronización de arranque por instante de servidor (cuenta atrás compartida) para que todos los jugadores empiecen al mismo tiempo.

**Modo sin conexión (red local)**
- Partidas por WiFi sin backend: el host levanta un servidor WebSocket y anuncia la sala por mDNS, y los clientes la descubren y se conectan directamente.
- Descubrimiento de salas, lobby, partida y resultados funcionando con hasta 4 jugadores en la LAN, sin internet ni cuenta.

**Práctica individual**
- Sesión de un jugador sin red para los tres modos, con configuración de duración, dirección de traducción, categoría y rondas. No escribe en el historial ni en la nube.

**Cuenta y perfil**
- Autenticación con Google, email/contraseña (con recuperación de contraseña) o como invitado.
- Perfil con avatar personalizable (Dicebear), nombre visible, monedas y estadísticas globales agregadas del historial (partidas, porcentaje de victorias, WPM promedio y máximo, precisión).
- Historial de partidas persistido localmente con Hive.

**Economía y monetización**
- Sistema de monedas: se ganan al ganar partidas o viendo anuncios recompensados, y se gastan en desbloquear avatares. El saldo vive en la nube para usuarios conectados y en Hive para invitados.
- AdMob con banner en el shell, intersticiales cada 3 partidas y anuncios recompensados.

**Plataforma**
- Internacionalización completa (inglés, español y serbio) con ARB y `flutter gen-l10n`.
- Música de fondo y efectos de sonido con `flame_audio`, con control de sonido en Ajustes.
- Páginas legales (términos y privacidad) alojadas en Firebase Hosting y abiertas desde la app, actualizables sin publicar una nueva versión.
- Envío de feedback (bugs e ideas) desde la app hacia Firebase.
- Monitoreo con Crashlytics y Analytics, y diagnóstico de red que distingue "sin internet" de "Google bloqueado desde esta IP".

## Stack técnico

| Área | Tecnología |
|---|---|
| Framework | [Flutter](https://flutter.dev) (Dart `^3.11.5`) |
| Gestión de estado | [Riverpod](https://riverpod.dev) |
| Navegación | [go_router](https://pub.dev/packages/go_router) |
| Backend / tiempo real | [Firebase](https://firebase.google.com) (Auth, Realtime Database, Analytics, Crashlytics) |
| Persistencia local | [Hive](https://pub.dev/packages/hive) |
| Validación de formularios | [formz](https://pub.dev/packages/formz) |
| Modelos inmutables | [Freezed](https://pub.dev/packages/freezed) + [json_serializable](https://pub.dev/packages/json_serializable) |
| Red local (LAN) | [bonsoir](https://pub.dev/packages/bonsoir) (mDNS) + WebSockets |
| Monetización | [google_mobile_ads](https://pub.dev/packages/google_mobile_ads) |
| Audio | [flame_audio](https://pub.dev/packages/flame_audio) |
| Avatares | [dicebear](https://pub.dev/packages/dicebear_core) |
| Páginas legales | [webview_flutter](https://pub.dev/packages/webview_flutter) |
| Tipografías | [google_fonts](https://pub.dev/packages/google_fonts) |

## Arquitectura del proyecto

El código sigue una organización por *features*, cada una separada en capas (`domain`, `data`, `application`, `presentation`), lo que facilita mantener el proyecto ordenado a medida que crece:

```
lib/
├── core/                 # Tema, widgets reutilizables, utilidades y providers globales
│   ├── ads/              # Controladores de AdMob (banner, intersticial, recompensado)
│   ├── audio/            # Música de fondo y efectos de sonido
│   ├── coins/            # Lógica de monedas (ganar, gastar, persistir)
│   ├── l10n/             # Controlador de idioma persistente
│   ├── legal/            # URLs de páginas legales en Firebase Hosting
│   ├── network/          # Diagnóstico de conectividad
│   ├── theme/            # Colores, tipografías y estilos del sistema visual
│   └── utils/            # Banco de palabras, diccionario de traducción, ranking
├── features/
│   ├── auth/             # Login, registro, invitado y recuperación de contraseña
│   ├── matchmaking/      # Salas, creación/unión, lobby, home y práctica
│   ├── sprint/           # Lógica y pantallas del modo Contrarreloj
│   ├── duel/             # Lógica y pantallas del modo Duelo
│   ├── basta/            # Ruleta de letras, rondas, corrección y veto
│   ├── offline/          # Modo LAN: host, descubrimiento mDNS, lobby y resultados
│   ├── history/          # Historial de partidas y estadísticas globales (Hive)
│   ├── profile/          # Perfil, avatares, monedas, ajustes y estadísticas
│   ├── feedback/         # Reportes de bugs e ideas hacia Firebase
│   └── splash/           # Pantalla de arranque y decisión de ruta inicial
├── l10n/                 # Catálogos ARB (en, es, sr) generados
├── app_router.dart       # Configuración de rutas (go_router)
├── app_shell.dart        # Shell con bottom nav y banner
└── main.dart             # Punto de entrada
```

Cada feature define su propio repositorio (`domain/repositories`) y su implementación concreta sobre Firebase, Hive o la red local (`data/repositories`), así que cambiar de proveedor de datos en el futuro no debería tocar la lógica de negocio ni la UI. Las reglas de juego están implementadas como funciones puras, fuera de los widgets, para que se puedan testear sin UI.

## Requisitos previos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.11.5` o superior).
- Un proyecto de [Firebase](https://console.firebase.google.com/) con **Authentication** (Google y Email/Password) y **Realtime Database** habilitados.
- Los archivos de configuración de Firebase de tu propio proyecto (`google-services.json` para Android, `firebase_options.dart` generado con la [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/), etc.).

## Instalación

```bash
# Clona el repositorio
git clone https://github.com/RogoSanchez/type-fast.git
cd type_fast

# Instala las dependencias
flutter pub get

# Genera los archivos de Freezed / json_serializable / localizaciones
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

### Configuración de Firebase

1. Crea un proyecto en Firebase.
2. Habilita **Authentication** (proveedores Google y Email/Password) y **Realtime Database**.
3. Ejecuta la FlutterFire CLI para generar tu propio `firebase_options.dart`:

   ```bash
   flutterfire configure
   ```

4. Despliega las reglas de la base de datos incluidas en `database.rules.json` si vas a usar tu propio proyecto de Firebase.

### Ejecutar la app

```bash
flutter run
```

La app está preparada para **Android e iOS** desde el mismo código base.

## Tests

El proyecto incluye 291 pruebas sobre la lógica de juego y la app: reglas de puntuación de los tres modos, controladores de Sprint, Duelo y Basta, sincronización LAN, diccionario de traducción, banco de palabras, recuperación de salas, validación de formularios, monedas y compra de avatares, entre otras.

```bash
flutter test
```

## Build de release

El `Makefile` incluye los comandos usados para publicar en Google Play:

```bash
make bump-build   # Incrementa el número de compilación en pubspec.yaml
make build-aab    # Compila el App Bundle de release
make release      # Ambos pasos en cadena
```

## Contribuir

Si encuentras un bug o tienes una idea para una mejora, las contribuciones son bienvenidas:

1. Haz un fork del repositorio.
2. Crea una rama para tu cambio (`git checkout -b feature/mi-mejora`).
3. Ejecuta `flutter test` para confirmar que no hay regresiones.
4. Haz commit de tus cambios y abre un Pull Request.

## Licencia

Este proyecto está bajo la licencia [GNU GPL v3](LICENSE.md).
