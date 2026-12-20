# Plan de Implementación: Rendimiento RoomEntry + Perfil + Nombre Home

## Objetivo
Eliminar el tirón al entrar/salir rápido de `/room-entry` (sin audio, sin create/join), eliminar el tirón de primera apertura de Perfil permitiendo entrar a la pantalla con overlay loading, y corregir que cambiar el nombre no hidrata el título del Home (`GreetingBox`).

## Diagnóstico verificado

### 1. RoomEntry entrar/salir rápido (no es audio ni create/join)
- `room_entry_screen.dart:46-53`: `LayoutBuilder > SingleChildScrollView > ConstrainedBox(minHeight) > Column(center)` fuerza doble pasada de layout en cada frame de la transición. Entrar/salir rápido encola 2 transiciones `go_router` con Home + RoomEntry montados a la vez.
- `neo_button.dart:97-123` (x3 en RoomEntry): `AnimatedContainer 90ms` anima `margin + decoration + BoxShadow + Matrix4`, alloc por frame. `label.toUpperCase():139` + `TextStyle` no const por build.
- `mode_card.dart:64-83` (x3 en Home debajo): `AnimatedContainer 120ms` sigue animando durante el `push`.
- `room_entry_help_button.dart:30-50`: `Tooltip + Semantics + GestureDetector + NeoBox` + lookup `l10n` por build.
- `home_screen.dart:50-52` al `pop`: `watch(staleRoomsCleanup + currentUser + recoverMyRoom)` reconstruye todo (`LayoutBuilder + Scroll + 3x ModeCard + GreetingBox`) + `BgMusic.init/play` en `initState` + resize del banner ad.
- `app_router.dart:134-138`: transición Material por defecto (fade+slide) compone 2 pantallas full brutalistas con `Border 4px + BoxShadow` = overdraw.

### 2. Perfil primer tirón
- `core/widgets/avatar_icon.dart:35,57,65`: `Style.parse(x4) + Avatar().svg + SvgPicture.string` en hilo UI dentro del `build`. Solo 1ª vez por `_svgCache/_pictureCache`.
- `profile_controller.dart:92-97`: `watch(currentUser).value` (null al inicio) + `watch(userPrefsProvider)` (Future 1 frame en `loading`) = flash `CircularProgressIndicator -> ListView` + doble emisión (Hive instantáneo como invitado, luego RTDB 10s cambia a conectado).
- `profile_screen.dart:24-26`: `loading: Center(CircularProgressIndicator)` sin skeleton de misma altura.
- `Transform.rotate(-0.03) + NeoBox BoxShadow` sobre SVG recién rasterizado + banner ad que cambia altura + `JetBrains Mono w800` primera carga de glyphs.
- Patrón existente a reutilizar: `core/widgets/loading_overlay.dart` (hoy solo en `settings`/`avatar` como `_saving`).

### 3. Cambio de nombre no hidrata Home
- `settings_screen.dart:50` → `profile_controller.dart:115-116` (conectado) → `auth_controller.dart:65-70` → `firebase_auth_repository.dart:220-227`: solo `updateProfile + RTDB update`. Sin `reload()`, sin `cacheCloudProfile`, sin tocar Hive.
- `currentUserProvider = StreamProvider(authStateChanges().asyncMap(_toProfile))`: `authStateChanges` no emite en update de perfil. El `invalidate` re-suscribe y re-lee RTDB con timeout 10s → Home (`home_screen.dart:51,58` → `GreetingBox(name)`) tarda o no refresca. Invitado sí va porque hace `setDisplayName + invalidate(userPrefsProvider)` síncrono.

## Pasos de Ejecución
- [x] **Paso 1: [RoomEntry / Layout]** - En `room_entry_screen.dart`: quitar `LayoutBuilder`, usar `SingleChildScrollView + Center + ConstrainedBox(maxWidth)` plano; extraer header y botones a widgets `const` en `widgets/`; cachear `toUpperCase()` y `TextStyle const`; `RepaintBoundary` en header.
  - Verificación: `flutter run --profile` entrar/salir 5x rápido sin jank >16ms en timeline
  - Ejecutado: creados `widgets/room_entry_header.dart` (RepaintBoundary + estilos const) y `widgets/room_entry_actions.dart`; `room_entry_screen.dart` sin `LayoutBuilder` (MediaQuery 1 pasada, maxWidth 560), `l10n` 1 lookup + `toUpperCase` 1x. `flutter analyze` OK.
- [x] **Paso 2: [Core / NeoButton + ModeCard]** - En `neo_button.dart` y `mode_card.dart`: animar solo `Transform` (no `margin/decoration`), `BoxShadow` y `TextStyle` a `const`, cachear `label.toUpperCase()` en campo final.
  - Verificación: `flutter analyze` + timeline sin allocs por frame durante press
  - Ejecutado: `NeoButton` usa `TweenAnimationBuilder` solo para `Transform.translate` con `Container` cacheado en `child` (decoración solo 2 builds por tap), `_upper` en `initState/didUpdateWidget`, `_baseStyle const`; `ModeCard` igual con `AppHardShadow.offsetMd const` y estilos const. `flutter analyze` OK. Visual idéntico (4px, 90/120ms easeOut).
- [x] **Paso 3: [Router / Transición]** - En `app_router.dart` ruta `/room-entry`: `pageBuilder` con `FadeTransition` 150ms (o `NoTransition`) en vez de slide+fade por defecto.
  - Verificación: `flutter run --profile` composición 1 capa durante push/pop
  - Ejecutado: `CustomTransitionPage` fade 150ms ida/vuelta. `flutter analyze` OK.
- [x] **Extra: [Tema / AppTextStyles]** - Creado `core/theme/app_text_styles.dart` (familia correcta `JetBrainsMono`, antes los widgets usaban `'JetBrains Mono'` con espacio = fallback + lookup por build). Migrados `neo_button`, `mode_card`, `room_entry_header`, `room_entry_actions` a consts centrales.
  - Verificación: `flutter analyze` OK.
- [x] **Paso 4: [Home / Rebuild al pop]** - En `home_screen.dart`: `watch(currentUser)` → `select(displayName)`, `BgMusic.init` 1x con flag (el tab vive en el shell), `AvatarIcon.warmup()` post-frame. `staleRoomsCleanup` se deja en cada build por pedido explícito.
  - Verificación: DevTools rebuild counter: `pop` no reconstruye `ModeCard`s
  - Ejecutado: `select(displayName)`, `_musicStarted`, warmup. `flutter analyze` OK.
- [x] **Paso 5: [Perfil / Nombre Home]** - En `firebase_auth_repository.dart:updateDisplayName`: `await user.reload()` + `cacheCloudProfile(displayName)` + `setDisplayName` local; `updateAvatarId` igual con su caché; en `auth_controller.dart`: invalidar `currentUserProvider` + `userPrefsProvider`; en `profile_controller.dart:saveDisplayName`: escritura local optimista también conectado.
  - Verificación: `flutter test` + manual: cambio conectado → volver a `/home` muestra nuevo sin reinicio
  - Ejecutado. Causa raíz: `authStateChanges` no emite en update de perfil; sin `reload+cache` el `invalidate` re-leía RTDB (hasta 10s) o dato viejo.
- [x] **Paso 6: [Perfil / Overlay sin tirón]** - En `profile_screen.dart`: entra siempre (`ProfileSkeleton` misma altura, sin SVG/rotación) + `LoadingOverlay` mientras `isLoading`; en `avatar_icon.dart`: `warmup()` pre-genera `Style.parse` + SVG default; llamado desde Home post-frame.
  - Verificación: primera apertura entra inmediato con overlay, sin salto de layout
  - Ejecutado: creados `widgets/profile_skeleton.dart`, `AvatarIcon.warmup()`. `flutter analyze` OK.
- [x] **Paso 7: [QA]** - `flutter analyze + flutter test` verdes; manual en gama baja: room-entry rápido, perfil 1ª vez, rename.
  - Verificación: `flutter analyze && flutter test`
  - Ejecutado: `flutter test` **292/292 passed**. `flutter analyze`: 1 warning pre-existente en `game_rules_dialog.dart` (no tocado). Tests `room_entry_screen_test.dart` ajustados con `scrollUntilVisible` (la fuente real `JetBrainsMono` es más alta que el fallback anterior y el botón practicar queda bajo el fold de 600px en tests).

## Análisis exhaustivo por archivo (priorizado)

### Alto
- `matchmaking/presentation/screens/room_entry_screen.dart`: quitar `LayoutBuilder`, dividir en `widgets/room_entry_header.dart`, `widgets/room_entry_actions.dart`.
- `matchmaking/presentation/screens/home_screen.dart`: `select`, sin `LayoutBuilder` anidado, `GreetingBox const`, cleanup 1x.
- `core/widgets/neo_button.dart`: `AnimatedContainer → AnimatedSlide/Transform`, estilos const.
- `matchmaking/presentation/widgets/mode_card.dart`: mismo que NeoButton + `RepaintBoundary` por card.
- `auth/data/repositories/firebase_auth_repository.dart:220`: `reload + cache` tras rename/avatar.
- `profile/application/profile_controller.dart:92`: seed con caché, escritura optimista.
- `core/widgets/avatar_icon.dart:35,57`: `Style` estáticos + warmup fuera del build.

### Medio
- `app_router.dart`: validar `state.extra is GameMode`, transiciones baratas, sin `go()` en build.
- `core/providers.dart:40,183`: `ref.watch` → `ref.read` en factories, `audioSyncProvider` sin side-effect en build (mover a `listen`).
- `matchmaking/application/room_controller.dart:417` + `firebase_room_repository.dart:284`: `limitToLast(50)` + dispose del stream al `pop`.
- `matchmaking/application/dictionary_categories.dart` + `core/utils/translation_dictionary.dart`: parse en isolate (`compute`) + precarga.
- `profile/presentation/screens/profile_screen.dart`: skeleton + `keepAlive` del branch.
- `profile/presentation/screens/avatar_picker_screen.dart`: `RepaintBoundary` por tile + precache SVG.
- `history/presentation/screens/history_screen.dart`: `ListView.builder + keepAlives:false`.
- `core/init/app_init.dart` + `main.dart`: `Future.wait(Firebase, Hive)`, diferir analytics, `precacheImage` post-frame.

### Bajo
- `splash/presentation/screens/splash_screen.dart`: `TweenAnimationBuilder → AnimatedOpacity`, precache `typefast.webp`.
- `app_shell.dart`: `AnimatedContainer+Matrix4 → AnimatedSlide`, tabs const.
- `core/audio/neo_button_sound.dart`: `AudioPool(min:1,max:2,lowLatency)` para click 4KB; diferir tras primer frame.
- `pubspec.yaml`: quitar `google_fonts` (se usa fuente bundlada) o migrar; `webview_flutter → url_launcher`; declarar o borrar `sounds/explotation.wav`.
- `sprint/basta/duel screens`: `select` granular, `RepaintBoundary` en playfield/rueda, no `l10n.toUpperCase()` en ticks, cachear `TextPainter`.

## Criterios de aceptación
- Entrar/salir de `/room-entry` 5x rápido sin tirón perceptible en `--profile`.
- Perfil 1ª vez entra de inmediato con overlay/skeleton, sin salto.
- Rename conectado hidrata `GreetingBox` al volver sin reinicio.
- `flutter analyze` y `flutter test` verdes.

## Notas
- Arquitectura: lógica en controllers/providers, widgets solo composición; un widget por archivo en `widgets/` si supera ~100 líneas; `const` siempre posible; colores solo de `AppColors`.
- Scope estricto a rendimiento + rename; no commitear sin pedido explícito.

## Fix: cleanup solo salas propias (Permission denied)
- Causa: `FirebaseMatchRepository.cleanupStaleRooms` recorría **todas** las salas y borraba cualquier `open/paused/match` vencida, incluidas las de otros hosts → reglas RTDB deniegan el `remove` (`W/RepoOperation setValue ... Permission denied`).
- Cambio en `firebase_match_repository.dart`: `FirebaseAuth` inyectado (opcional, default `instance`); sin uid no se limpia nada; salas: `skip` salvo `data['host'] == uid`; partidas: `skip` salvo `hostId == uid` o `players` contiene uid; cada `remove` con try/catch best-effort.
- Verificación: `flutter analyze` OK, `flutter test` **292/292 passed**.
- Causa raíz del intento de borrado ajeno: `MatchmakingController.findMatch` (flujo invitado, líneas 122/127) y `cancel()` llamaban a `MatchRepository.leaveRoom`, que hacía `_rooms.child(roomId).remove()` incondicional. Siendo invitado de una sala con `host != yo`, el `remove` es denegado por reglas. Fix en `FirebaseMatchRepository.leaveRoom`: lee la sala y solo borra entera si `data['host'] == uid`; si no, retira solo `players/{uid}` (nodo propio permitido); sin uid o sin sala, no-op. Todo best-effort sin intentar escrituras denegadas (el `catch` solo no bastaba: el SDK loguea el `Permission denied` aunque se capture).
- Aclaración campo: en `rooms` es `host`, en `activeMatches` es `hostId`. Los `setValue ... /activeMatches/... Permission denied` venían de updates a RAÍZ del match (`update()` loguea `setValue` en esa ruta) intentados sin el rol que exige cada hijo (`status/durationSeconds/startTimestamp/letter*/scores/...` = host; `finished`/`finishedAt` = miembro). Fix: `_readMatch` + `_isMatchHost/_isMatchMember` y guardia previa en `startMatch`, `setBastaLetter/Seed`, `setBastaPhase` (host o `correcting`+miembro), `commitBastaScores`, `nextBastaRound`, `finishBastaMatch` (host), `finishMatch` (miembro) y el sellado de `resolveWinner` (miembro, reutiliza el snapshot ya leído). Sin rol o sin match: no-op, sin intentar la escritura.

## Follow-up splash release (rama `feat/splash-startup-bar`, diagnóstico confirmado: UMP/Ads)
- Orden cambiado a Firebase → Hive → Audio → Sesión → **Ads al final** para aislar al culpable.
- `AppInit.initAds({isCancelled})` + `_requestUmpConsent({isCancelled})`: si el splash ya navegó (timeout con UMP colgado), se aborta antes de mostrar el consentimiento e inicializar el SDK — antes ese trabajo seguía en fondo y relentizaba los primeros segundos del login (hasta popup de consentimiento sobre el login).
- El controlador pasa `isCancelled: () => !mounted || destination != waiting` (cortocircuito seguro tras `dispose`).
- Verificación: `flutter analyze` limpio + `flutter test test/splash_screen_test.dart` 2/2 verdes.
