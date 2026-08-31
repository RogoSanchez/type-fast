import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/translation_dictionary.dart';
import '../domain/entities/game_mode.dart';
import '../domain/entities/room.dart';
import '../domain/entities/room_visibility.dart';
import 'room_config.dart';
import 'room_controller.dart';

/// Identifica un editor de configuración de sala. Es la clave de la familia de
/// [roomConfigControllerProvider]: cada combinación transporte + modo + sala
/// editada tiene su propio editor.
///
/// Las categorías por defecto del basta viajan en la clave: son texto
/// **localizado** (un controller no puede leer `context.l10n`) y tienen que
/// estar en el estado inicial, porque Riverpod prohíbe modificar un provider
/// durante `initState` / `didChangeDependencies`.
class RoomConfigKey {
  const RoomConfigKey({
    required this.transport,
    required this.mode,
    this.editingRoomId,
    this.bastaDefaults = const [],
  });

  final RoomConfigTransport transport;
  final GameMode mode;

  /// `null` = se está creando una sala nueva.
  final String? editingRoomId;

  final List<String> bastaDefaults;

  @override
  bool operator ==(Object other) =>
      other is RoomConfigKey &&
      other.transport == transport &&
      other.mode == mode &&
      other.editingRoomId == editingRoomId &&
      _sameList(other.bastaDefaults, bastaDefaults);

  @override
  int get hashCode => Object.hash(
        transport,
        mode,
        editingRoomId,
        Object.hashAll(bastaDefaults),
      );
}

bool _sameList(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Editor de la configuración de una sala: online o LAN, creación o edición.
///
/// Reemplaza los tres editores que vivían dentro de las pantallas
/// (`create_room_screen`, `lan_create_screen` y —vía [PracticeConfigController]—
/// `practice_config_screen`). No crea ni hostea nada: eso sigue siendo trabajo
/// de `RoomController` / `OfflineRoomController`; aquí solo vive el estado de
/// edición y su ensamblado.
class RoomConfigController extends StateNotifier<RoomConfigState> {
  RoomConfigController(this._ref, this._key)
      : super(RoomConfigState.initial(
          transport: _key.transport,
          mode: _key.mode,
          editingRoomId: _key.editingRoomId,
          bastaCategories:
              _key.mode == GameMode.basta ? _key.bastaDefaults : const [],
        )) {
    final roomId = _key.editingRoomId;
    if (roomId != null) _watchRoom(roomId);
  }

  final Ref _ref;
  final RoomConfigKey _key;

  /// Precarga los ajustes de la sala a editar y sigue sus cambios en vivo.
  ///
  /// El `read` inicial no es opcional: `ref.listen` NO entrega el valor actual,
  /// solo futuras emisiones, y sin él el modo se quedaba en `sprint` para
  /// siempre cuando el lobby ya tenía la sala cacheada.
  void _watchRoom(String roomId) {
    final cached = _ref.read(roomStreamProvider(roomId)).value;
    if (cached != null) _applyRoom(cached);

    _ref.listen<AsyncValue<Room?>>(roomStreamProvider(roomId), (prev, next) {
      final room = next.value;
      if (room != null) _applyRoom(room);
    });
  }

  void _applyRoom(Room room) {
    if (room.id != state.editingRoomId) return;
    state = state.fromRoom(room, bastaFallback: _key.bastaDefaults);
  }

  // ── Ediciones ───────────────────────────────────────────────────────────

  void setTimerSeconds(int seconds) =>
      state = state.copyWith(timerSeconds: seconds);

  void setMaxPlayers(int players) =>
      state = state.copyWith(maxPlayers: players);

  void setVisibility(RoomVisibility visibility) =>
      state = state.copyWith(visibility: visibility);

  void setDirection(TranslationDirection direction) =>
      state = state.copyWith(direction: direction);

  void setCategory(String category) => state = state.copyWith(category: category);

  void setRounds(int rounds) => state = state.copyWith(rounds: rounds);

  /// Añade una categoría al editor de basta. Devuelve `false` (y no cambia
  /// nada) si el nombre está vacío o ya estaba: así la pantalla sabe si debe
  /// vaciar el campo de texto o conservar lo escrito.
  bool addBastaCategory(String raw) {
    final next = withCategoryAdded(state.bastaCategories, raw);
    if (identical(next, state.bastaCategories)) return false;
    state = state.copyWith(bastaCategories: next);
    return true;
  }

  void removeBastaCategory(String category) => state = state.copyWith(
        bastaCategories: withCategoryRemoved(state.bastaCategories, category),
      );

  // ── Envío ───────────────────────────────────────────────────────────────

  /// Crea la sala online o guarda los ajustes de la que se está editando.
  ///
  /// No navega: `create_room_screen` ya observa `roomControllerProvider` para
  /// saltar al lobby.
  Future<void> submit() async {
    final rooms = _ref.read(roomControllerProvider.notifier);
    if (state.isEditing) {
      await rooms.updateSettings(
        maxPlayers: state.maxPlayers,
        timerSeconds: state.timerSeconds,
        visibility: state.visibility,
        direction: state.directionForMode,
        category: state.categoryForMode,
        rounds: state.roundsForMode,
        categories: state.categoriesForMode,
      );
      return;
    }
    await rooms.createRoom(
      state.mode,
      maxPlayers: state.maxPlayers,
      timerSeconds: state.timerSeconds,
      visibility: state.visibility,
      direction: state.directionForMode,
      category: state.categoryForMode,
      rounds: state.roundsForMode,
      categories: state.categoriesForMode,
    );
  }
}

final roomConfigControllerProvider = StateNotifierProvider.autoDispose
    .family<RoomConfigController, RoomConfigState, RoomConfigKey>(
  (ref, key) => RoomConfigController(ref, key),
);
