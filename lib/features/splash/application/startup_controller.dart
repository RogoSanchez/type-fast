import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/neo_button_sound.dart';
import '../../../core/init/app_init.dart';
import '../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../auth/domain/entities/user_profile.dart';

/// Adónde debe ir la app cuando el splash termina.
enum SplashDestination {
  /// Todavía se espera el delay mínimo o la resolución de la sesión.
  waiting,
  home,
  login,
}

/// Resultado publicado por `main()` con lo que `AppInit.run()` resolvió
/// pre-UI (Firebase + Hive). El splash lo lee para que los dos primeros
/// pasos de la barra reflejen el resultado real y no una animación.
///
/// Valor por defecto todo-`false` (p. ej. en widget tests, donde `main()`
/// no corre): los pasos se muestran como fallidos pero el arranque sigue
/// su curso degradado igual que en producción sin red.
final appInitResultProvider = Provider<AppInitResult>(
  (_) => const AppInitResult(
    firebaseReady: false,
    hiveReady: false,
    adsReady: false,
    totalMillis: 0,
  ),
);

/// Estado de un paso del arranque.
enum StartupStepStatus { pending, ok, failed }

/// Un paso del arranque con su etiqueta localizada y su estado.
///
/// La etiqueta es una función y no un `String` ya resuelto porque el
/// controlador no tiene `BuildContext`: la pantalla la resuelve con
/// `context.l10n` al pintar.
@immutable
class StartupStep {
  const StartupStep({
    required this.label,
    this.status = StartupStepStatus.pending,
  });

  final String Function(AppLocalizations l10n) label;
  final StartupStepStatus status;

  bool get done => status != StartupStepStatus.pending;

  StartupStep copyWith({StartupStepStatus? status}) =>
      StartupStep(label: label, status: status ?? this.status);
}

/// Foto del arranque: pasos, posición actual y destino de navegación.
@immutable
class StartupState {
  const StartupState({
    required this.steps,
    required this.currentIndex,
    required this.destination,
  });

  /// Los 5 servicios enlazados a la barra (el delay mínimo de marca no es
  /// un servicio: solo retiene la navegación, no mueve la barra).
  ///
  /// Orden diagnóstico: Ads va al FINAL a propósito para aislar si UMP/Ads
  /// es el paso que se cuelga en release (si la barra se clava al 80%,
  /// el culpable es Ads; si se clava antes, es otro).
  factory StartupState.initial() => StartupState(
    steps: [
      StartupStep(label: (l10n) => l10n.splashStepFirebase),
      StartupStep(label: (l10n) => l10n.splashStepHive),
      StartupStep(label: (l10n) => l10n.splashStepAudio),
      StartupStep(label: (l10n) => l10n.splashStepSession),
      StartupStep(label: (l10n) => l10n.splashStepAds),
    ],
    currentIndex: 0,
    destination: SplashDestination.waiting,
  );

  final List<StartupStep> steps;
  final int currentIndex;
  final SplashDestination destination;

  /// Progreso real 0..1: pasos completados (ok o fallidos) sobre el total.
  double get progress =>
      steps.isEmpty ? 0 : steps.where((s) => s.done).length / steps.length;

  bool get allDone => steps.every((s) => s.done);
}

/// Política de arranque de la app con progreso enlazado a los servicios.
///
/// Corre los 5 pasos secuencialmente; cada uno va envuelto en try/catch con
/// timeout propio: si un servicio falla se marca como fallido pero cuenta
/// como completado y el arranque sigue degradado. Se navega a `home`/`login`
/// cuando los pasos terminan (o vence el timeout global de seguridad) **y**
/// pasó el delay mínimo de marca — igual que antes, pero ahora la barra
/// refleja servicios reales en vez de un spinner ciego.
class StartupController extends StateNotifier<StartupState> {
  StartupController(this._ref) : super(StartupState.initial()) {
    _run();
  }

  /// Delay mínimo para que la marca sea visible.
  static const minimumDelay = Duration(milliseconds: 1200);

  /// Cinturón de seguridad si la sesión (o un paso) no resuelve.
  static const networkTimeout = Duration(seconds: 6);

  final Ref _ref;

  Timer? _delayTimer;
  Timer? _timeoutTimer;
  ProviderSubscription<AsyncValue<UserProfile?>>? _authSub;
  bool _delayElapsed = false;
  UserProfile? _sessionUser;

  /// El único reloj del arranque: lo completa el timeout global o el
  /// `dispose()`. Los pasos compiten contra él (ver [_bounded]) en vez de
  /// crear cada uno su `.timeout()`: así un servicio colgado no deja
  /// timers pendientes tras navegar.
  final Completer<void> _deadline = Completer<void>();

  /// Espera [work] hasta el deadline global; si el deadline llega antes,
  /// devuelve [fallback]. El resultado tardío se traga para que un error
  /// posterior al deadline nunca se reporte como no manejado.
  Future<T> _bounded<T>(Future<T> work, T fallback) {
    if (_deadline.isCompleted) return Future.value(fallback);
    // ignore: discarded_futures
    work.then((_) {}, onError: (_) {});
    return Future.any([work, _deadline.future.then((_) => fallback)]);
  }

  Future<void> _run() async {
    // Los timers arrancan en sincrónico (sin esperar a los pasos): el
    // timeout global debe poder disparar aunque un paso se cuelgue.
    _delayTimer = Timer(minimumDelay, () {
      _delayElapsed = true;
      _maybeNavigate();
    });

    _timeoutTimer = Timer(networkTimeout, () {
      if (state.destination != SplashDestination.waiting) return;
      // Seguridad: se marca todo como completado (lo pendiente, como
      // fallido) y se navega a `/login` para no atrapar al usuario —
      // **sin** cerrar sesión ni borrar la credencial persistida.
      _markAllDone();
      _navigate(SplashDestination.login);
      _ref.invalidate(userPrefsProvider);
    });

    // Pasos 0-1 (Firebase + Hive): ya resolvieron pre-UI en `main()`; aquí
    // solo se publica su resultado real en la barra, sin re-ejecutarlos.
    final boot = _ref.read(appInitResultProvider);
    _complete(0, boot.firebaseReady);
    if (!mounted) return;
    _complete(1, boot.hiveReady);
    if (!mounted) return;

    // Paso 2 (Audio): preload del pool de clicks, acotado por el deadline.
    _setCurrent(2);
    bool audioOk = false;
    try {
      audioOk = await _bounded(NeoButtonSound.init().then((_) => true), false);
    } catch (_) {
      audioOk = false;
    }
    if (!mounted || state.destination != SplashDestination.waiting) return;
    _complete(2, audioOk);

    // Paso 3 (Sesión): se completa cuando `currentUserProvider` deja de
    // estar cargando (haya usuario o no, e incluso con error: resolver a
    // "sin sesión" también es una resolución válida que no bloquea).
    _setCurrent(3);
    _authSub = _ref.listen<AsyncValue<UserProfile?>>(
      currentUserProvider,
      (_, next) => _onSession(next),
    );
    _onSession(_ref.read(currentUserProvider));

    // Paso 4 (Ads, AL FINAL a propósito): experimento diagnóstico — antes
    // era fire-and-forget; ahora es un paso rastreado acotado por el
    // deadline global (nunca lanza: `initAds` es total). Si la barra se
    // clava al 80% en release, el culpable es UMP/Ads.
    //
    // `isCancelled` evita que el trabajo pendiente siga en fondo tras
    // navegar (p. ej. timeout con UMP colgado): sin esto el SDK trabajaba
    // y hasta mostraba el consentimiento sobre el login, haciendo lentos
    // sus primeros segundos.
    _setCurrent(4);
    bool adsOk = false;
    try {
      adsOk = await _bounded(
        AppInit.initAds(
          isCancelled: () =>
              !mounted || state.destination != SplashDestination.waiting,
        ),
        false,
      );
    } catch (_) {
      adsOk = false;
    }
    if (!mounted || state.destination != SplashDestination.waiting) return;
    _complete(4, adsOk);

    _maybeNavigate();
  }

  void _onSession(AsyncValue<UserProfile?> authState) {
    if (!mounted || state.destination != SplashDestination.waiting) return;
    if (authState.isLoading || authState.isRefreshing) return;
    _sessionUser = authState.valueOrNull;
    _complete(3, true);
    _maybeNavigate();
  }

  void _maybeNavigate() {
    if (!mounted ||
        state.destination != SplashDestination.waiting ||
        !_delayElapsed ||
        !state.allDone) {
      return;
    }
    _timeoutTimer?.cancel();
    _navigate(
      _sessionUser != null ? SplashDestination.home : SplashDestination.login,
    );
    _ref.invalidate(userPrefsProvider);
  }

  void _navigate(SplashDestination destination) {
    if (!mounted || state.destination != SplashDestination.waiting) return;
    final steps = List<StartupStep>.of(state.steps);
    state = StartupState(
      steps: steps,
      currentIndex: steps.length - 1,
      destination: destination,
    );
  }

  void _setCurrent(int index) {
    if (!mounted) return;
    state = StartupState(
      steps: List<StartupStep>.of(state.steps),
      currentIndex: index,
      destination: state.destination,
    );
  }

  void _complete(int index, bool ok) {
    if (!mounted) return;
    final steps = List<StartupStep>.of(state.steps);
    steps[index] = steps[index].copyWith(
      status: ok ? StartupStepStatus.ok : StartupStepStatus.failed,
    );
    if (!ok && kDebugMode) {
      debugPrint('[Startup] step $index failed, continuing degraded');
    }
    state = StartupState(
      steps: steps,
      currentIndex: index,
      destination: state.destination,
    );
  }

  void _markAllDone() {
    if (!mounted) return;
    final steps = state.steps
        .map((s) => s.done ? s : s.copyWith(status: StartupStepStatus.failed))
        .toList();
    state = StartupState(
      steps: steps,
      currentIndex: steps.length - 1,
      destination: state.destination,
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _timeoutTimer?.cancel();
    _authSub?.close();
    // Libera las carreras pendientes: sus continuaciones están blindadas
    // (`mounted` + destino) y no crean timers, así que no dejan residue.
    if (!_deadline.isCompleted) _deadline.complete();
    super.dispose();
  }
}

/// `autoDispose`: cada entrada al splash reinicia el arranque y su barra.
final startupControllerProvider =
    StateNotifierProvider.autoDispose<StartupController, StartupState>(
      (ref) => StartupController(ref),
    );
