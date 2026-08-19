// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Room _$RoomFromJson(Map<String, dynamic> json) => _Room(
  id: json['id'] as String,
  hostId: json['hostId'] as String,
  hostName: json['hostName'] as String,
  mode: $enumDecode(_$GameModeEnumMap, json['mode']),
  code: json['code'] as String,
  visibility:
      $enumDecodeNullable(_$RoomVisibilityEnumMap, json['visibility']) ??
      RoomVisibility.public,
  maxPlayers: (json['maxPlayers'] as num).toInt(),
  timerSeconds: (json['timerSeconds'] as num).toInt(),
  status: json['status'] as String? ?? 'lobby',
  dictDirection: json['dictDirection'] as String? ?? 'es-en',
  category: json['category'] as String? ?? '',
  rounds: (json['rounds'] as num?)?.toInt() ?? 5,
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  createdAt: (json['createdAt'] as num).toInt(),
  matchId: json['matchId'] as String?,
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, RoomPlayer.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, RoomPlayer>{},
);

Map<String, dynamic> _$RoomToJson(_Room instance) => <String, dynamic>{
  'id': instance.id,
  'hostId': instance.hostId,
  'hostName': instance.hostName,
  'mode': _$GameModeEnumMap[instance.mode]!,
  'code': instance.code,
  'visibility': _$RoomVisibilityEnumMap[instance.visibility]!,
  'maxPlayers': instance.maxPlayers,
  'timerSeconds': instance.timerSeconds,
  'status': instance.status,
  'dictDirection': instance.dictDirection,
  'category': instance.category,
  'rounds': instance.rounds,
  'categories': instance.categories,
  'createdAt': instance.createdAt,
  'matchId': instance.matchId,
  'players': instance.players,
};

const _$GameModeEnumMap = {
  GameMode.duel: 'duel',
  GameMode.sprint: 'sprint',
  GameMode.basta: 'basta',
};

const _$RoomVisibilityEnumMap = {
  RoomVisibility.public: 'public',
  RoomVisibility.private: 'private',
};
