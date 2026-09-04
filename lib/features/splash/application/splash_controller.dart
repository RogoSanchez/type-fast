import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/bg_music.dart';
import '../../../core/audio/neo_button_sound.dart';
import '../../../core/providers.dart';
import '../../auth/domain/entities/user_profile.dart';

/// Adónde debe ir la app cuando el splash termina.
enum SplashDestination {
  /// Todavía se espera el delay mínimo o la resolución de la sesión.
  waiting,
  home,
  login,
}

/// Política de arranque de la app.
///
/// Sale del splash cuando se cumplen **las dos** condiciones: pasó el delay
/// mínimo de marca y el estado de sesión resolvió. Si la sesión no resuelve
/// dentro de [networkTimeout] (conexión mala o nula), navega igual a `/login`
/// para no dejar al usuario atrapado en el spinner — **sin** cerrar sesión ni
/// borrar la credencial persistida de Firebase Auth: si la conexión vuelve,
/// `LoginScreen` ya escucha `currentUserProvider` y navega sola.
class SplashController extends StateNotifier<SplashDestination> {
  SplashController(this._ref) : super(SplashDestination.waiting) {
    _start();
  }

  /// Delay mínimo para que la marca sea visible.
  static const minimumDelay = Duration(milliseconds: 1200);

  /// Cinturón de seguridad si `currentUserProvider` no resuelve.
  static const networkTimeout = Duration(seconds: 6);

  final Ref _ref;

  Timer? _delayTimer;
  Timer? _timeoutTimer;
  bool _delayElapsed = false;
  bool _audioReady = false;
  ProviderSubscription<AsyncValue<UserProfile?>>? _authSub;

  void _start() {
    _delayTimer = Timer(minimumDelay, () {
      _delayElapsed = true;
      _resolve(_ref.read(currentUserProvider));
    });

    _timeoutTimer = Timer(networkTimeout, () {
      if (state != SplashDestination.waiting) return;
      state = SplashDestination.login;
      _ref.invalidate(userPrefsProvider);
    });

    _authSub = _ref.listen<AsyncValue<UserProfile?>>(
      currentUserProvider,
      (_, next) => _resolve(next),
    );

    _preloadAudio();
  }

  Future<void> _preloadAudio() async {
    try {
      await Future.wait([
        BgMusic.init(),
        NeoButtonSound.init(),
      ]).timeout(const Duration(seconds: 5));
      if (kDebugMode) debugPrint('[Splash] audio preload ready');
    } catch (e) {
      if (kDebugMode) debugPrint('[Splash] audio preload timeout/error: $e');
    } finally {
      _audioReady = true;
      try {
        await BgMusic.play();
      } catch (_) {}
      _resolve(_ref.read(currentUserProvider));
    }
  }

  void _resolve(AsyncValue<UserProfile?> authState) {
    if (state != SplashDestination.waiting || !_delayElapsed || !_audioReady) return;
    if (authState.isLoading || authState.isRefreshing) return;

    _timeoutTimer?.cancel();
    state = authState.valueOrNull != null
        ? SplashDestination.home
        : SplashDestination.login;

    _ref.invalidate(userPrefsProvider);
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _timeoutTimer?.cancel();
    _authSub?.close();
    super.dispose();
  }
}

/// `autoDispose`: cada entrada al splash reinicia la cuenta del delay.
final splashControllerProvider =
    StateNotifierProvider.autoDispose<SplashController, SplashDestination>(
  (ref) => SplashController(ref),
);
