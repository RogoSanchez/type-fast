import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/translation_dictionary.dart';
import 'game_mode.dart';
import 'room_player.dart';
import 'room_visibility.dart';

part 'room.freezed.dart';
part 'room.g.dart';

/// Una sala de juego previa a la partida (nodo `rooms/{roomId}`).
///
/// El `id` de la sala no vive en Firebase (es la key del nodo), por lo que la
/// lectura desde [Room.fromJson] espera que el repositorio lo inyecte.
///
/// Clase base sellada con ÚNICAMENTE los campos comunes a todos los modos.
/// Cada modo es una variante sellada con sus propios campos:
///
///  - [SprintRoom]: sin campos propios.
///  - [DuelRoom]: dirección del diccionario (`dictDirection`) y categoría
///    (`category`).
///  - [BastaRoom]: número de rondas (`rounds`) y categorías (`categories`).
///
/// Firebase RTDB guarda el registro con el discriminador textual `mode`
/// ('sprint' | 'duel' | 'basta'); [Room.fromJson] lo despacha por ese campo
/// para reconstruir la variante correcta (mismo patrón que `Match`).
@freezed
sealed class Room with _$Room {
  const Room._();

  const factory Room.sprint({
    required String id,
    required String hostId,
    required String hostName,
    required GameMode mode,
    required String code,
    @Default(RoomVisibility.public) RoomVisibility visibility,
    required int maxPlayers,
    required int timerSeconds,
    @Default('lobby') String status,
    required int createdAt,
    String? matchId,
    /// Instante (ms epoch) en que el host perdió la conexión y la guardia
    /// `onDisconnect` dejó la sala en `status == 'paused'`. `null` mientras el
    /// host está conectado o la sala no está en pausa.
    int? hostDisconnectedAt,
    @Default(<String, RoomPlayer>{}) Map<String, RoomPlayer> players,
  }) = SprintRoom;

  const factory Room.duel({
    required String id,
    required String hostId,
    required String hostName,
    required GameMode mode,
    required String code,
    @Default(RoomVisibility.public) RoomVisibility visibility,
    required int maxPlayers,
    required int timerSeconds,
    @Default('lobby') String status,
    required int createdAt,
    String? matchId,
    int? hostDisconnectedAt,
    @Default(<String, RoomPlayer>{}) Map<String, RoomPlayer> players,
    /// Dirección del diccionario del modo Duelo (clave estable: `es-en`/`en-es`).
    @Default('es-en') String dictDirection,
    /// Categoría del diccionario elegida por el host (`''` = todas).
    @Default('') String category,
  }) = DuelRoom;

  const factory Room.basta({
    required String id,
    required String hostId,
    required String hostName,
    required GameMode mode,
    required String code,
    @Default(RoomVisibility.public) RoomVisibility visibility,
    required int maxPlayers,
    required int timerSeconds,
    @Default('lobby') String status,
    required int createdAt,
    String? matchId,
    int? hostDisconnectedAt,
    @Default(<String, RoomPlayer>{}) Map<String, RoomPlayer> players,
    /// Número de rondas de la partida.
    @Default(5) int rounds,
    /// Categorías de la ronda de basta (las fija el host al crear la sala).
    @Default(<String>[]) List<String> categories,
  }) = BastaRoom;

  /// Dirección de traducción resuelta desde [DuelRoom.dictDirection].
  ///
  /// Vive en la base para que los consumidores tipados como [Room] la usen
  /// sin patrón match previo. Fuera de [DuelRoom] devuelve el default
  /// `es-en` (mismo comportamiento que cuando el campo vivía denormalizado en
  /// todas las salas).
  TranslationDirection get direction => switch (this) {
        final DuelRoom duel => TranslationDirection.fromKey(duel.dictDirection),
        _ => TranslationDirection.fromKey('es-en'),
      };

  /// Categoría del diccionario elegida por el host (modo duelo). Fuera de
  /// [DuelRoom] devuelve `''` (equivalente a "todas").
  String get category => switch (this) {
        final DuelRoom duel => duel.category,
        _ => '',
      };

  /// Número de rondas de la partida (modo basta). Fuera de [BastaRoom]
  /// devuelve `1`.
  int get rounds => switch (this) {
        final BastaRoom basta => basta.rounds,
        _ => 1,
      };

  /// Categorías de la ronda (modo basta). Fuera de [BastaRoom] devuelve una
  /// lista vacía.
  List<String> get categories => switch (this) {
        final BastaRoom basta => basta.categories,
        _ => const <String>[],
      };

  /// El jugador anfitrión de la sala (o `null` si no está en `players`).
  RoomPlayer? get host => players[hostId];

  /// `true` cuando la sala alcanzó su capacidad máxima.
  bool get isFull => players.length >= maxPlayers;

  /// `true` cuando hay al menos un jugador y todos marcaron `ready`.
  bool get allReady =>
      players.isNotEmpty && players.values.every((p) => p.ready);

  /// `true` cuando la sala está cerrada (ya no admite nuevos jugadores).
  bool get isClosed => status == 'closed';

  /// Deserializa por discriminador textual `mode`, tal y como lo guarda RTDB
  /// en `rooms/{roomId}`.
  ///
  ///  - `'sprint'` -> [SprintRoom]
  ///  - `'duel'`   -> [DuelRoom]
  ///  - `'basta'`  -> [BastaRoom]
  ///  - cualquier otro/faltante -> [FormatException] clara.
  factory Room.fromJson(Map<String, dynamic> json) => switch (json['mode']) {
        'sprint' => _$SprintRoomFromJson(json),
        'duel' => _$DuelRoomFromJson(json),
        'basta' => _$BastaRoomFromJson(json),
        final other => throw FormatException(
            'Modo de sala desconocido en rooms: $other',
          ),
      };
}
