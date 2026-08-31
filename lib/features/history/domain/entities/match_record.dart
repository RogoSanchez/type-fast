import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/match_outcome.dart';

part 'match_record.freezed.dart';
part 'match_record.g.dart';

/// Registro de una partida finalizada, guardado localmente en Hive.
@freezed
abstract class MatchRecord with _$MatchRecord {
  const factory MatchRecord({
    required String matchId,
    required GameMode mode,
    required MatchOutcome outcome,
    required int score,
    required double wpm,
    required double accuracy,
    required int playedAt,
  }) = _MatchRecord;

  factory MatchRecord.fromJson(Map<String, dynamic> json) =>
      _$MatchRecordFromJson(json);
}