// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MatchRecord _$MatchRecordFromJson(Map<String, dynamic> json) => _MatchRecord(
  matchId: json['matchId'] as String,
  mode: $enumDecode(_$GameModeEnumMap, json['mode']),
  outcome: $enumDecode(_$MatchOutcomeEnumMap, json['outcome']),
  score: (json['score'] as num).toInt(),
  wpm: (json['wpm'] as num).toDouble(),
  accuracy: (json['accuracy'] as num).toDouble(),
  playedAt: (json['playedAt'] as num).toInt(),
);

Map<String, dynamic> _$MatchRecordToJson(_MatchRecord instance) =>
    <String, dynamic>{
      'matchId': instance.matchId,
      'mode': _$GameModeEnumMap[instance.mode]!,
      'outcome': _$MatchOutcomeEnumMap[instance.outcome]!,
      'score': instance.score,
      'wpm': instance.wpm,
      'accuracy': instance.accuracy,
      'playedAt': instance.playedAt,
    };

const _$GameModeEnumMap = {
  GameMode.duel: 'duel',
  GameMode.sprint: 'sprint',
  GameMode.basta: 'basta',
};

const _$MatchOutcomeEnumMap = {
  MatchOutcome.win: 'win',
  MatchOutcome.loss: 'loss',
  MatchOutcome.draw: 'draw',
};
