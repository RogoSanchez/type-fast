# ⚡ Type Fast

**Type Fast** es un juego de mecanografía y traducción en tiempo real hecho con Flutter. Reta a tus amigos (o a cualquiera en una sala pública) a escribir rápido y traducir mejor, y mide quién teclea con más velocidad y precisión.

No es "otro" test de mecanografía: es un juego multijugador, con salas, códigos de invitación, historial de partidas y estadísticas globales, corriendo sobre Firebase en tiempo real.

## ¿Qué se puede jugar?

El juego tiene dos modos, ambos multijugador y sincronizados en vivo contra tu rival:

- **🎯 Duelo (Traducción)** — Aparece una palabra en español o inglés y tienes que escribir su traducción antes que tu oponente. Soporta múltiples respuestas válidas por palabra (sinónimos) y categorías gramaticales (verbos, sustantivos, adjetivos...).
- **🌧️ Sprint (Palabras cayendo)** — Las palabras caen por la pantalla y hay que teclearlas antes de que lleguen abajo, compitiendo por WPM (palabras por minuto) y precisión contra el progreso de tu rival en vivo.

Además:

- **Salas públicas o privadas** con código de invitación para jugar con amigos.
- **Historial de partidas** guardado localmente (Hive) con tus resultados anteriores.
- **Estadísticas globales** de rendimiento y perfil con avatar personalizable.
- **Autenticación** con Google, email/contraseña o como invitado.
- **Feedback in-app** para que los usuarios reporten bugs o sugerencias directamente a Firebase.

## Stack técnico

| Área | Tecnología |
|---|---|
| Framework | [Flutter](https://flutter.dev) (Dart) |
| Gestión de estado | [Riverpod](https://riverpod.dev) |
| Navegación | [go_router](https://pub.dev/packages/go_router) |
| Backend / tiempo real | [Firebase](https://firebase.google.com) (Auth, Realtime Database) |
| Persistencia local | [Hive](https://pub.dev/packages/hive) |
| Modelos inmutables | [Freezed](https://pub.dev/packages/freezed) + [json_serializable](https://pub.dev/packages/json_serializable) |
| Avatares | [dicebear](https://pub.dev/packages/dicebear_core) |
| Tipografías | [google_fonts](https://pub.dev/packages/google_fonts) |

La app está preparada para correr en **Android, iOS, Linux, macOS, Windows y Web**, gracias a que Flutter compila para todas esas plataformas desde el mismo código.

## Arquitectura del proyecto

El código sigue una organización por *features*, cada una separada en capas (`domain`, `data`, `application`, `presentation`), lo que facilita mantener el proyecto ordenado a medida que crece:

```
lib/
├── core/                 # Tema, widgets reutilizables, utilidades y providers globales
├── features/
│   ├── auth/             # Login, registro e invitado
│   ├── duel/              # Lógica y pantallas del modo Duelo
│   ├── sprint/            # Lógica y pantallas del modo Sprint
│   ├── matchmaking/       # Salas, creación/unión, lobby y home
│   ├── history/           # Historial de partidas (Hive)
│   ├── profile/           # Perfil, avatar y estadísticas
│   └── feedback/          # Feedback de usuarios
├── app_router.dart        # Configuración de rutas (go_router)
├── app_shell.dart         # Shell/estructura general de la app
└── main.dart              # Punto de entrada
```

Cada feature define su propio repositorio (`domain/repositories`) y su implementación concreta sobre Firebase o Hive (`data/repositories`), así que cambiar de proveedor de datos en el futuro no debería tocar la lógica de negocio ni la UI.

## Empezando

### Requisitos previos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.11.5` o superior).
- Un proyecto de [Firebase](https://console.firebase.google.com/) con **Authentication** (Google + Email/Password) y **Realtime Database** habilitados.
- Los archivos de configuración de Firebase para tu propio proyecto (`google-services.json` para Android, `firebase_options.dart` generado con la [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/), etc.).

### Instalación

```bash
# Clona el repositorio
git clone https://github.com/<tu-usuario>/type_fast.git
cd type_fast

# Instala las dependencias
flutter pub get

# Genera los archivos de Freezed / json_serializable
dart run build_runner build --delete-conflicting-outputs
```

### Configura Firebase

1. Crea un proyecto en Firebase.
2. Habilita **Authentication** (proveedores Google y Email/Password) y **Realtime Database**.
3. Ejecuta la FlutterFire CLI para generar tu propio `firebase_options.dart`:

   ```bash
   flutterfire configure
   ```

4. Despliega las reglas de la base de datos incluidas en `database.rules.json` si vas a usar tu propio proyecto de Firebase.

### Ejecuta la app

```bash
flutter run
```

## Tests

El proyecto incluye pruebas unitarias para la lógica de juego más sensible (cálculo de ganador, controladores de Duelo y Sprint, diccionario de traducción y banco de palabras):

```bash
flutter test
```

## Contribuir

¿Encontraste un bug o tienes una idea para una mejora? Las contribuciones son bienvenidas:

1. Haz un fork del repositorio.
2. Crea una rama para tu cambio (`git checkout -b feature/mi-mejora`).
3. Haz commit de tus cambios y abre un Pull Request.

## Licencia

Este proyecto está bajo la licencia GPL3.
