import '../../../core/utils/translation_dictionary.dart';
import '../domain/entities/game_mode.dart';
import '../domain/entities/room.dart';
import '../domain/entities/room_visibility.dart';

/// Transporte de la sala que se está configurando.
///
/// Online y LAN comparten el editor entero salvo dos cosas: la LAN no ofrece
/// pública/privada (toda sala LAN se anuncia por mDNS) y admite un tiempo de
/// partida más largo.
enum RoomConfigTransport { online, lan }

/// Opciones de duración de una sala online: rango sensato de 30 a 120 s
/// (plan §T9).
const List<int> kOnlineTimerOptions = [30, 60, 90, 120];

/// Opciones de duración de una sala LAN: como la online más 180 s.
const List<int> kLanTimerOptions = [30, 60, 90, 120, 180];

/// Devuelve la opción de [options] más cercana a [duration].
///
/// Único sitio donde vive esta regla: el valor nativo de cada modo casi nunca
/// coincide con una opción del editor (el duelo son 20 s, así que cae al
/// mínimo de 30 s; el sprint usa su 60 s nativo).
int nearestTimerOption(int duration, List<int> options) =>
    options.reduce((a, b) => (a - duration).abs() <= (b - duration).abs() ? a : b);

/// Añade [raw] a [current] normalizada. Devuelve la MISMA lista si el nombre
/// está vacío o ya estaba (el editor no admite duplicados).
List<String> withCategoryAdded(List<String> current, String raw) {
  final name = raw.trim();
  if (name.isEmpty || current.contains(name)) return current;
  return [...current, name];
}

/// Quita [category] de [current].
List<String> withCategoryRemoved(List<String> current, String category) =>
    current.where((c) => c != category).toList();

/// Estado del editor de configuración de una sala (online o LAN), tanto al
/// crearla como al editar los ajustes de una existente.
///
/// Los campos que solo aplican a un modo (dirección/categoría del duelo,
/// rondas/categorías del basta) viven aquí siempre; son los getters
/// `…ForMode` los que deciden qué se manda y qué va en `null`, para que el
/// ensamblado no esté duplicado entre crear y guardar.
class RoomConfigState {
  const RoomConfigState({
    required this.transport,
    required this.mode,
    required this.timerSeconds,
    this.editingRoomId,
    this.maxPlayers = 2,
    this.visibility = RoomVisibility.public,
    this.direction = TranslationDirection.esToEn,
    this.category = '',
    this.rounds = 5,
    this.bastaCategories = const [],
    this.loading = false,
  });

  /// Configuración inicial de un editor: el tiempo nativo del modo ajustado a
  /// la opción más cercana del transporte.
  factory RoomConfigState.initial({
    required RoomConfigTransport transport,
    required GameMode mode,
    String? editingRoomId,
    List<String> bastaCategories = const [],
  }) {
    final options = transport == RoomConfigTransport.lan
        ? kLanTimerOptions
        : kOnlineTimerOptions;
    return RoomConfigState(
      transport: transport,
      mode: mode,
      editingRoomId: editingRoomId,
      timerSeconds: nearestTimerOption(mode.defaultDuration, options),
      maxPlayers: transport == RoomConfigTransport.lan ? 4 : 2,
      bastaCategories: bastaCategories,
      // En edición los ajustes reales llegan con la sala; hasta entonces el
      // editor muestra su estado de carga.
      loading: editingRoomId != null,
    );
  }

  final RoomConfigTransport transport;
  final GameMode mode;
  final int timerSeconds;

  /// Id de la sala que se está editando; `null` = se está creando una nueva.
  final String? editingRoomId;

  final int maxPlayers;
  final RoomVisibility visibility;

  /// Ajustes del modo duelo.
  final TranslationDirection direction;
  final String category;

  /// Ajustes del modo basta.
  final int rounds;
  final List<String> bastaCategories;

  /// `true` mientras se precargan los ajustes de la sala a editar.
  final bool loading;

  bool get isEditing => editingRoomId != null;
  bool get isDuel => mode == GameMode.duel;
  bool get isBasta => mode == GameMode.basta;

  List<int> get timerOptions => transport == RoomConfigTransport.lan
      ? kLanTimerOptions
      : kOnlineTimerOptions;

  /// La LAN no ofrece pública/privada: toda sala se anuncia por mDNS.
  bool get showsVisibility => transport == RoomConfigTransport.online;

  // ── Ensamblado por modo (un solo sitio para crear y para guardar) ────────

  TranslationDirection? get directionForMode => isDuel ? direction : null;
  String? get categoryForMode => isDuel ? category : null;
  int? get roundsForMode => isBasta ? rounds : null;
  List<String>? get categoriesForMode =>
      (isBasta && bastaCategories.isNotEmpty) ? bastaCategories : null;

  RoomConfigState copyWith({
    GameMode? mode,
    int? timerSeconds,
    int? maxPlayers,
    RoomVisibility? visibility,
    TranslationDirection? direction,
    String? category,
    int? rounds,
    List<String>? bastaCategories,
    bool? loading,
  }) =>
      RoomConfigState(
        transport: transport,
        editingRoomId: editingRoomId,
        mode: mode ?? this.mode,
        timerSeconds: timerSeconds ?? this.timerSeconds,
        maxPlayers: maxPlayers ?? this.maxPlayers,
        visibility: visibility ?? this.visibility,
        direction: direction ?? this.direction,
        category: category ?? this.category,
        rounds: rounds ?? this.rounds,
        bastaCategories: bastaCategories ?? this.bastaCategories,
        loading: loading ?? this.loading,
      );

  /// Vuelca los ajustes de [room] en el editor.
  ///
  /// [bastaFallback] son las categorías por defecto ya localizadas: el editor
  /// no puede leer `l10n`, así que se las inyecta la pantalla.
  RoomConfigState fromRoom(Room room, {List<String> bastaFallback = const []}) =>
      copyWith(
        loading: false,
        mode: room.mode,
        timerSeconds: nearestTimerOption(room.timerSeconds, timerOptions),
        maxPlayers: room.maxPlayers,
        visibility: room.visibility,
        direction: room.direction,
        category: room.category,
        rounds: room.mode == GameMode.basta ? room.rounds : rounds,
        bastaCategories: room.mode == GameMode.basta
            ? (room.categories.isNotEmpty
                ? List.of(room.categories)
                : bastaFallback)
            : bastaCategories,
      );
}
