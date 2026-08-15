import 'package:freezed_annotation/freezed_annotation.dart';

part 'player_state.freezed.dart';
part 'player_state.g.dart';

/// Estado en vivo de un jugador dentro de una partida.
@freezed
abstract class PlayerState with _$PlayerState {
  const factory PlayerState({
    @Default('') String displayName,
    @Default(0) double progress,
    @Default(0) int currentIndex,
    @Default(0) int errors,
    @Default(0) double wpm,
    @Default(false) bool finished,
    @Default(0) int finishTimestamp,
    @Default(0) int score,
    @Default(0) int skips,
  }) = _PlayerState;

  factory PlayerState.fromJson(Map<String, dynamic> json) =>
      _$PlayerStateFromJson(json);
}