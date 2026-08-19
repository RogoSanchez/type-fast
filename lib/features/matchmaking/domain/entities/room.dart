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
@freezed
abstract class Room with _$Room {
  const factory Room({
    required String id,
    required String hostId,
    required String hostName,
    required GameMode mode,
    required String code,
    @Default(RoomVisibility.public) RoomVisibility visibility,
    required int maxPlayers,
    required int timerSeconds,
    @Default('lobby') String status,
    /// Dirección del diccionario del modo Duelo (clave estable: `es-en`/`en-es`).
    /// Solo aplica al modo duelo; en sprint se ignora.
    @Default('es-en') String dictDirection,
    /// Categoría del diccionario elegida por el host (`''` = todas).
    /// Solo aplica al modo duelo; en sprint se ignora.
    @Default('') String category,
    /// Número de rondas de la partida. Solo aplica al modo basta; en duel y
    /// sprint se ignora.
    @Default(5) int rounds,
    /// Categorías de la ronda de basta (las fija el host al crear la sala).
    /// Solo aplica al modo basta; vacío en duel y sprint.
    @Default(<String>[]) List<String> categories,
    required int createdAt,
    String? matchId,
    @Default(<String, RoomPlayer>{}) Map<String, RoomPlayer> players,
  }) = _Room;

  const Room._();

  /// Dirección de traducción resuelta desde [dictDirection].
  TranslationDirection get direction => TranslationDirection.fromKey(dictDirection);

  /// El jugador anfitrión de la sala (o `null` si no está en `players`).
  RoomPlayer? get host => players[hostId];

  /// `true` cuando la sala alcanzó su capacidad máxima.
  bool get isFull => players.length >= maxPlayers;

  /// `true` cuando hay al menos un jugador y todos marcaron `ready`.
  bool get allReady =>
      players.isNotEmpty && players.values.every((p) => p.ready);

  /// `true` cuando la sala está cerrada (ya no admite nuevos jugadores).
  bool get isClosed => status == 'closed';

  factory Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);
}
