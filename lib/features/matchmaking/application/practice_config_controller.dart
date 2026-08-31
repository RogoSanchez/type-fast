import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/translation_dictionary.dart';
import '../domain/entities/game_mode.dart';
import 'practice_config.dart';
import 'room_config.dart';

/// Identifica un editor de práctica. Es la clave de la familia de
/// [practiceConfigControllerProvider].
///
/// Las categorías por defecto del basta viajan en la clave, no en una llamada
/// de siembra: son texto **localizado** (el controller no puede leer
/// `context.l10n`) y tienen que estar puestas ya en el estado inicial, porque
/// Riverpod prohíbe modificar un provider durante `initState` /
/// `didChangeDependencies`.
class PracticeConfigKey {
  const PracticeConfigKey({required this.mode, this.bastaDefaults = const []});

  final GameMode mode;
  final List<String> bastaDefaults;

  @override
  bool operator ==(Object other) =>
      other is PracticeConfigKey &&
      other.mode == mode &&
      _sameList(other.bastaDefaults, bastaDefaults);

  @override
  int get hashCode => Object.hash(mode, Object.hashAll(bastaDefaults));
}

bool _sameList(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Editor de la configuración de una sesión de práctica (un jugador, sin red).
///
/// Es el hermano pequeño de `RoomConfigController`: mismas reglas de edición de
/// categorías y de tiempo, pero sobre el value object [PracticeConfig], sin
/// jugadores, rondas ni visibilidad.
class PracticeConfigController extends StateNotifier<PracticeConfig> {
  PracticeConfigController(this.key)
      : super(
          PracticeConfig.forMode(key.mode).copyWith(
            categories:
                key.mode == GameMode.basta ? key.bastaDefaults : const [],
          ),
        );

  final PracticeConfigKey key;

  GameMode get mode => key.mode;
  bool get isBasta => mode == GameMode.basta;

  void setTimerSeconds(int seconds) =>
      state = state.copyWith(timerSeconds: seconds);

  void setDirection(TranslationDirection direction) =>
      state = state.copyWith(direction: direction);

  void setCategory(String category) => state = state.copyWith(category: category);

  /// Añade una categoría al editor de basta. Devuelve `false` (y no cambia
  /// nada) si el nombre está vacío o ya estaba.
  bool addCategory(String raw) {
    final next = withCategoryAdded(state.categories, raw);
    if (identical(next, state.categories)) return false;
    state = state.copyWith(categories: next);
    return true;
  }

  void removeCategory(String category) => state = state.copyWith(
        categories: withCategoryRemoved(state.categories, category),
      );

  /// Carga útil para la ruta `/practice`. Las categorías solo viajan en basta.
  PracticeRouteArgs get routeArgs => PracticeRouteArgs(
        mode: mode,
        config: isBasta ? state : state.copyWith(categories: const []),
      );
}

final practiceConfigControllerProvider = StateNotifierProvider.autoDispose
    .family<PracticeConfigController, PracticeConfig, PracticeConfigKey>(
  (ref, key) => PracticeConfigController(key),
);
