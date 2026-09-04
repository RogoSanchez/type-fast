import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:type_fast/core/ads/banner_ad_controller.dart';
import 'package:type_fast/core/audio/bg_music.dart';
import 'package:type_fast/core/audio/neo_button_sound.dart';
import 'package:type_fast/core/ads/interstitial_ad_controller.dart';
import 'package:type_fast/core/ads/rewarded_ad_controller.dart';
import 'package:type_fast/core/coins/coins_controller.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/core/utils/word_bank.dart';
import 'package:type_fast/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:type_fast/features/auth/data/repositories/user_prefs_repository.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/auth/domain/repositories/auth_repository.dart';
import 'package:type_fast/features/feedback/application/feedback_controller.dart';
import 'package:type_fast/features/feedback/data/repositories/firebase_feedback_repository.dart';
import 'package:type_fast/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:type_fast/features/history/data/hive_history_repository.dart';
import 'package:type_fast/features/history/domain/repositories/history_repository.dart';
import 'package:type_fast/features/matchmaking/data/repositories/firebase_match_repository.dart';
import 'package:type_fast/features/matchmaking/data/repositories/firebase_room_repository.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/match_repository.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/room_repository.dart';

/// *Web client ID* del proyecto Firebase para el login de Google.
///
///  OBLIGATORIO para que Google funcione: sin él, `google_sign_in` no
/// devuelve el `idToken` y el login falla. Copia aquí el *client ID* de tipo
/// **Web** de tu proyecto Firebase (Firebase console → Project settings →
/// tus apps → Web app → Web client ID), que es la cadena terminada en
/// `.apps.googleusercontent.com`. Tiene que estar en el `google-services.json`
/// del proyecto, en la sección `oauth_client` con `client_type: 3` (Web) —
/// NO el de `client_type: 1` (Android, trae `android_info` con el SHA-1):
/// pasarle ese por error produce el error en runtime "[28444] Developer
/// console is not set up correctly".
const String kGoogleWebClientId = '1002851251686-p31budesp8cv0ortuv7eptkgv8evg32s.apps.googleusercontent.com';

/// Repositorios base. Se pueden sustituir por mocks en tests.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    userPrefsRepository: ref.watch(userPrefsRepositoryProvider),
    googleServerClientId: kGoogleWebClientId.isEmpty ? null : kGoogleWebClientId,
  ),
);

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => FirebaseMatchRepository(),
);


final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => FirebaseRoomRepository(),
);

/// Limpieza best-effort de salas huérfanas al entrar en la pantalla principal:
/// purga salas legacy 'open' abandonadas y salas 'paused' (host desconectado)
/// que superaron la ventana de reconexión de 1 min. Corre UNA vez por sesión de
/// app con usuario autenticado (el resultado del FutureProvider se cachea).
final staleRoomsCleanupProvider = FutureProvider<void>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return;
  try {
    await ref.watch(matchRepositoryProvider).cleanupStaleRooms();
  } catch (_) {
    // Best-effort: sin conexión o sin permisos no se limpia nada.
  }
});

/// Detecta la sala del HOST pendiente de recuperación al arrancar la app
  /// (Camino A). Si el usuario creó una sala y cerró la app con conexión
  /// inestable, la guardia onDisconnect la dejó en `paused` con
  /// `hostDisconnectedAt`. Este provider SOLO la detecta y devuelve la sala si
  /// sigue dentro de la ventana de gracia (< 1 min); NO la recupera ni borra:
  /// la decisión la toma la UI (notificación flotante con Sí/No).
  ///
  /// Devuelve `null` si no hay sala pendiente, ya venció o ya no sirve.
  final recoverMyRoomProvider = FutureProvider<Room?>((ref) async {
    final user = await ref.watch(currentUserProvider.future);
    if (user == null) return null;

    final prefs = ref.watch(userPrefsRepositoryProvider);
    final roomId = await prefs.readLastHostedRoomId();
    if (roomId == null) return null;

    final repo = ref.watch(roomRepositoryProvider);
    Room? room;
    try {
      room = await repo
          .watchRoom(roomId)
          .first
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      room = null;
    }
    if (room == null || room.status != 'paused') {
      // La sala arrancó, se borró o quedó en otro estado: no hay nada que
      // preguntar.
      return null;
    }

    final disconnectedAt = room.hostDisconnectedAt ?? 0;
    final age = DateTime.now().millisecondsSinceEpoch - disconnectedAt;
    if (disconnectedAt == 0 || age < 0 || age >= 60000) {
      // Fuera de la ventana de gracia: ya no se puede recuperar.
      await prefs.clearLastHostedRoomId();
      return null;
    }
    return room;
  });

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HiveHistoryRepository(),
);

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => FirebaseFeedbackRepository(),
);

final feedbackControllerProvider =
    StateNotifierProvider<FeedbackController, FeedbackState>(
  (ref) => FeedbackController(ref.watch(feedbackRepositoryProvider), ref),
);

/// Reservorio de palabras (modo Sprint) y diccionario de traducciones (modo
/// Duelo) accesibles desde la capa de aplicación/presentación. El repo Firebase
/// los instancia internamente; aquí se usan para el modo práctica (local).
final wordBankProvider = Provider<WordBank>((ref) => WordBank());

final translationDictionaryProvider =
    Provider<TranslationDictionary>((ref) => TranslationDictionary());

/// Usuario autenticado actualmente (reacciona a cambios de sesión).
final currentUserProvider = StreamProvider<UserProfile?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Preferencias locales del perfil (avatar, nombre, ajustes generales).
final userPrefsRepositoryProvider = Provider<UserPrefsRepository>(
  (ref) => UserPrefsRepository(),
);

final userPrefsProvider = FutureProvider<UserPrefs>(
  (ref) => ref.watch(userPrefsRepositoryProvider).load(),
);

/// Banner ad mostrado en el `AppShell`. Vive toda la sesión de la app: el
/// shell se desmonta y remonta en cada `go()` que sale/vuelve a él (ej. al
/// entrar y salir de una partida), y con `autoDispose` eso destruía y
/// recargaba el anuncio en cada partida.
final bannerAdControllerProvider =
    StateNotifierProvider<BannerAdController, BannerAdState>(
  (ref) => BannerAdController()..load(),
);

/// Intersticial mostrado entre partidas (cada N resultados). Vive toda la
/// sesión de la app.
final interstitialAdControllerProvider = Provider<InterstitialAdController>(
  (ref) {
    final controller = InterstitialAdController(
      userPrefsRepository: ref.watch(userPrefsRepositoryProvider),
    )..load();
    ref.onDispose(controller.dispose);
    return controller;
  },
);

/// Anuncio recompensado (monedas a cambio de verlo). Vive toda la sesión de
/// la app y se recarga solo tras cada visualización.
final rewardedAdControllerProvider = Provider<RewardedAdController>(
  (ref) {
    final controller = RewardedAdController()..load();
    ref.onDispose(controller.dispose);
    return controller;
  },
);

/// Sistema de monedas: premios por victoria y por ver anuncios.
final coinsControllerProvider = Provider<CoinsController>(
  (ref) => CoinsController(ref),
);

final audioSyncProvider = Provider<void>((ref) {
  final prefs = ref.watch(userPrefsProvider).valueOrNull;
  if (prefs != null) {
    Future.microtask(() {
      BgMusic.setEnabled(prefs.soundEnabled);
      NeoButtonSound.setEnabled(prefs.soundEnabled);
    });
  }
});
