import 'package:freezed_annotation/freezed_annotation.dart';

part 'room_player.freezed.dart';
part 'room_player.g.dart';

/// Jugador dentro de una sala (nodo `rooms/{roomId}/players/{uid}`).
@freezed
abstract class RoomPlayer with _$RoomPlayer {
  const factory RoomPlayer({
    required String uid,
    required String displayName,
    @Default('default') String avatarId,
    required bool isHost,
    @Default(false) bool ready,
    @Default(0) int joinedAt,
  }) = _RoomPlayer;

  factory RoomPlayer.fromJson(Map<String, dynamic> json) =>
      _$RoomPlayerFromJson(json);
}
