// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SprintMatch _$SprintMatchFromJson(Map<String, dynamic> json) => SprintMatch(
  matchId: json['matchId'] as String,
  mode: $enumDecode(_$GameModeEnumMap, json['mode']),
  status: json['status'] as String? ?? 'waiting',
  startTimestamp: (json['startTimestamp'] as num?)?.toInt() ?? 0,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 60,
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, PlayerState.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, PlayerState>{},
  winnerId: json['winnerId'] as String?,
  hostId: json['hostId'] as String? ?? '',
  hostDisconnectedAt: (json['hostDisconnectedAt'] as num?)?.toInt(),
  wordList:
      (json['wordList'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  text: json['text'] as String? ?? '',
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SprintMatchToJson(SprintMatch instance) =>
    <String, dynamic>{
      'matchId': instance.matchId,
      'mode': _$GameModeEnumMap[instance.mode]!,
      'status': instance.status,
      'startTimestamp': instance.startTimestamp,
      'durationSeconds': instance.durationSeconds,
      'players': instance.players,
      'winnerId': instance.winnerId,
      'hostId': instance.hostId,
      'hostDisconnectedAt': instance.hostDisconnectedAt,
      'wordList': instance.wordList,
      'text': instance.text,
      'runtimeType': instance.$type,
    };

const _$GameModeEnumMap = {
  GameMode.duel: 'duel',
  GameMode.sprint: 'sprint',
  GameMode.basta: 'basta',
};

DuelMatch _$DuelMatchFromJson(Map<String, dynamic> json) => DuelMatch(
  matchId: json['matchId'] as String,
  mode: $enumDecode(_$GameModeEnumMap, json['mode']),
  status: json['status'] as String? ?? 'waiting',
  startTimestamp: (json['startTimestamp'] as num?)?.toInt() ?? 0,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 60,
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, PlayerState.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, PlayerState>{},
  winnerId: json['winnerId'] as String?,
  hostId: json['hostId'] as String? ?? '',
  hostDisconnectedAt: (json['hostDisconnectedAt'] as num?)?.toInt(),
  dictDirection: json['dictDirection'] as String? ?? 'es-en',
  rounds:
      (json['rounds'] as List<dynamic>?)
          ?.map((e) => TranslationRound.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TranslationRound>[],
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$DuelMatchToJson(DuelMatch instance) => <String, dynamic>{
  'matchId': instance.matchId,
  'mode': _$GameModeEnumMap[instance.mode]!,
  'status': instance.status,
  'startTimestamp': instance.startTimestamp,
  'durationSeconds': instance.durationSeconds,
  'players': instance.players,
  'winnerId': instance.winnerId,
  'hostId': instance.hostId,
  'hostDisconnectedAt': instance.hostDisconnectedAt,
  'dictDirection': instance.dictDirection,
  'rounds': instance.rounds,
  'runtimeType': instance.$type,
};

BastaMatch _$BastaMatchFromJson(Map<String, dynamic> json) => BastaMatch(
  matchId: json['matchId'] as String,
  mode: $enumDecode(_$GameModeEnumMap, json['mode']),
  status: json['status'] as String? ?? 'waiting',
  startTimestamp: (json['startTimestamp'] as num?)?.toInt() ?? 0,
  durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 60,
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, PlayerState.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, PlayerState>{},
  winnerId: json['winnerId'] as String?,
  hostId: json['hostId'] as String? ?? '',
  hostDisconnectedAt: (json['hostDisconnectedAt'] as num?)?.toInt(),
  letter: json['letter'] as String? ?? '',
  letterSeed: (json['letterSeed'] as num?)?.toInt() ?? 0,
  spinStartAt: (json['spinStartAt'] as num?)?.toInt() ?? 0,
  roundStartAt: (json['roundStartAt'] as num?)?.toInt() ?? 0,
  answers:
      (json['answers'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, Map<String, String>.from(e as Map)),
      ) ??
      const <String, Map<String, String>>{},
  vetoes:
      (json['vetoes'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          (e as Map<String, dynamic>).map(
            (k, e) => MapEntry(
              k,
              (e as Map<String, dynamic>).map(
                (k, e) => MapEntry(k, Map<String, bool>.from(e as Map)),
              ),
            ),
          ),
        ),
      ) ??
      const <String, Map<String, Map<String, Map<String, bool>>>>{},
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  roundPhase: json['roundPhase'] as String? ?? 'letter',
  currentRound: (json['currentRound'] as num?)?.toInt() ?? 1,
  totalRounds: (json['totalRounds'] as num?)?.toInt() ?? 1,
  scores:
      (json['scores'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
  corrected:
      (json['corrected'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const <String, bool>{},
  ready:
      (json['ready'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const <String, bool>{},
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$BastaMatchToJson(BastaMatch instance) =>
    <String, dynamic>{
      'matchId': instance.matchId,
      'mode': _$GameModeEnumMap[instance.mode]!,
      'status': instance.status,
      'startTimestamp': instance.startTimestamp,
      'durationSeconds': instance.durationSeconds,
      'players': instance.players,
      'winnerId': instance.winnerId,
      'hostId': instance.hostId,
      'hostDisconnectedAt': instance.hostDisconnectedAt,
      'letter': instance.letter,
      'letterSeed': instance.letterSeed,
      'spinStartAt': instance.spinStartAt,
      'roundStartAt': instance.roundStartAt,
      'answers': instance.answers,
      'vetoes': instance.vetoes,
      'categories': instance.categories,
      'roundPhase': instance.roundPhase,
      'currentRound': instance.currentRound,
      'totalRounds': instance.totalRounds,
      'scores': instance.scores,
      'corrected': instance.corrected,
      'ready': instance.ready,
      'runtimeType': instance.$type,
    };
