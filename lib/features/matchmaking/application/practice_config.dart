import '../../../../core/utils/translation_dictionary.dart';
import '../domain/entities/game_mode.dart';

/// Configuración de una sesión de práctica (un jugador, sin red).
///
/// Es el subconjunto de la configuración de creación de sala que aplica a un
/// solo jugador: el tiempo de partida (ambos modos), la dirección + categoría
/// (modo Duelo) y, solo en el modo Basta, las categorías de la ronda. NO incluye
/// jugadores, rondas ni visibilidad (no tienen sentido en práctica).
class PracticeConfig {
  const PracticeConfig({
    required this.timerSeconds,
    this.direction = TranslationDirection.esToEn,
    this.category = '',
    this.categories = const [],
  });

  /// Opciones de duración disponibles (mismo rango que `CreateRoomScreen`).
  static const timerOptions = [30, 60, 90, 120];

  /// Configuración por defecto para [mode]: tiempo redondeado a la opción más
  /// cercana del valor nativo del modo.
  factory PracticeConfig.forMode(GameMode mode) => PracticeConfig(
        timerSeconds: _nearestTimerOption(mode.defaultDuration),
      );

  /// Duración de la partida (o de cada ronda en Basta) en segundos.
  final int timerSeconds;

  /// Dirección del diccionario del modo Duelo (ignorada en Sprint).
  final TranslationDirection direction;

  /// Categoría del diccionario ('', vacía = todas).
  final String category;

  /// Categorías de la ronda del modo Basta (vacío en duel/sprint).
  final List<String> categories;

  PracticeConfig copyWith({
    int? timerSeconds,
    TranslationDirection? direction,
    String? category,
    List<String>? categories,
  }) =>
      PracticeConfig(
        timerSeconds: timerSeconds ?? this.timerSeconds,
        direction: direction ?? this.direction,
        category: category ?? this.category,
        categories: categories ?? this.categories,
      );

  /// Devuelve la opción de duración más cercana a [duration].
  static int _nearestTimerOption(int duration) => timerOptions.reduce(
        (a, b) => (a - duration).abs() <= (b - duration).abs() ? a : b,
      );
}

/// Carga útil que viaja como `extra` en las rutas de práctica
/// (`/practice/config`, `/practice`, `/practice-result`): el modo elegido y la
/// configuración de la sesión.
class PracticeRouteArgs {
  const PracticeRouteArgs({required this.mode, required this.config});

  final GameMode mode;
  final PracticeConfig config;
}