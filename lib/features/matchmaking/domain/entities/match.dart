import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/translation_dictionary.dart';
import 'game_mode.dart';
import 'player_state.dart';
import 'translation_round.dart';

part 'match.freezed.dart';
part 'match.g.dart';

/// Una partida activa (nodo `activeMatches/{matchId}`).
@freezed
abstract class Match with _$Match {
  const factory Match({
    required String matchId,
    required GameMode mode,
    @Default('waiting') String status,
    @Default(0) int startTimestamp,
    @Default(60) int durationSeconds,
    @Default(<String>[]) List<String> wordList,
    @Default('') String text,
    /// Dirección del diccionario del modo duelo (`es-en`/`en-es`).
    @Default('es-en') String dictDirection,
    @Default(<TranslationRound>[]) List<TranslationRound> rounds,
    @Default(<String, PlayerState>{}) Map<String, PlayerState> players,
    String? winnerId,
  }) = _Match;

  const Match._();

  /// Dirección de traducción resuelta desde [dictDirection].
  TranslationDirection get direction => TranslationDirection.fromKey(dictDirection);

  bool get isPlaying => status == 'playing';
  bool get isWaiting => status == 'waiting';
  bool get isFinished => status == 'finished';

  factory Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);
}