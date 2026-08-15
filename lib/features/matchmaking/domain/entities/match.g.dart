// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Match _$MatchFromJson(Map<String, dynamic> json) => _Match(
  matchId: json['matchId'] as String,
  mode: $enumDecode(_$GameModeEnumMap, json['mode']),
  status: json['status'] as String? ?? 'waiting',
  startTimestamp: (json['startTimestamp'] as num?)?.toInt() ?? 0,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 60,
  wordList:
      (json['wordList'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  text: json['text'] as String? ?? '',
  dictDirection: json['dictDirection'] as String? ?? 'es-en',
  rounds:
      (json['rounds'] as List<dynamic>?)
          ?.map((e) => TranslationRound.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TranslationRound>[],
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, PlayerState.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, PlayerState>{},
  winnerId: json['winnerId'] as String?,
);

Map<String, dynamic> _$MatchToJson(_Match instance) => <String, dynamic>{
  'matchId': instance.matchId,
  'mode': _$GameModeEnumMap[instance.mode]!,
  'status': instance.status,
  'startTimestamp': instance.startTimestamp,
  'durationSeconds': instance.durationSeconds,
  'wordList': instance.wordList,
  'text': instance.text,
  'dictDirection': instance.dictDirection,
  'rounds': instance.rounds,
  'players': instance.players,
  'winnerId': instance.winnerId,
};

const _$GameModeEnumMap = {GameMode.duel: 'duel', GameMode.sprint: 'sprint'};
