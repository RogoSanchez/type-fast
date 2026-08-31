// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SprintRoom _$SprintRoomFromJson(Map<String, dynamic> json) => SprintRoom(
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
  createdAt: (json['createdAt'] as num).toInt(),
  matchId: json['matchId'] as String?,
  hostDisconnectedAt: (json['hostDisconnectedAt'] as num?)?.toInt(),
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, RoomPlayer.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, RoomPlayer>{},
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$SprintRoomToJson(SprintRoom instance) =>
    <String, dynamic>{
      'id': instance.id,
      'hostId': instance.hostId,
      'hostName': instance.hostName,
      'mode': _$GameModeEnumMap[instance.mode]!,
      'code': instance.code,
      'visibility': _$RoomVisibilityEnumMap[instance.visibility]!,
      'maxPlayers': instance.maxPlayers,
      'timerSeconds': instance.timerSeconds,
      'status': instance.status,
      'createdAt': instance.createdAt,
      'matchId': instance.matchId,
      'hostDisconnectedAt': instance.hostDisconnectedAt,
      'players': instance.players,
      'runtimeType': instance.$type,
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

DuelRoom _$DuelRoomFromJson(Map<String, dynamic> json) => DuelRoom(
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
  createdAt: (json['createdAt'] as num).toInt(),
  matchId: json['matchId'] as String?,
  hostDisconnectedAt: (json['hostDisconnectedAt'] as num?)?.toInt(),
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, RoomPlayer.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, RoomPlayer>{},
  dictDirection: json['dictDirection'] as String? ?? 'es-en',
  category: json['category'] as String? ?? '',
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$DuelRoomToJson(DuelRoom instance) => <String, dynamic>{
  'id': instance.id,
  'hostId': instance.hostId,
  'hostName': instance.hostName,
  'mode': _$GameModeEnumMap[instance.mode]!,
  'code': instance.code,
  'visibility': _$RoomVisibilityEnumMap[instance.visibility]!,
  'maxPlayers': instance.maxPlayers,
  'timerSeconds': instance.timerSeconds,
  'status': instance.status,
  'createdAt': instance.createdAt,
  'matchId': instance.matchId,
  'hostDisconnectedAt': instance.hostDisconnectedAt,
  'players': instance.players,
  'dictDirection': instance.dictDirection,
  'category': instance.category,
  'runtimeType': instance.$type,
};

BastaRoom _$BastaRoomFromJson(Map<String, dynamic> json) => BastaRoom(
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
  createdAt: (json['createdAt'] as num).toInt(),
  matchId: json['matchId'] as String?,
  hostDisconnectedAt: (json['hostDisconnectedAt'] as num?)?.toInt(),
  players:
      (json['players'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, RoomPlayer.fromJson(e as Map<String, dynamic>)),
      ) ??
      const <String, RoomPlayer>{},
  rounds: (json['rounds'] as num?)?.toInt() ?? 5,
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  $type: json['runtimeType'] as String?,
);

Map<String, dynamic> _$BastaRoomToJson(BastaRoom instance) => <String, dynamic>{
  'id': instance.id,
  'hostId': instance.hostId,
  'hostName': instance.hostName,
  'mode': _$GameModeEnumMap[instance.mode]!,
  'code': instance.code,
  'visibility': _$RoomVisibilityEnumMap[instance.visibility]!,
  'maxPlayers': instance.maxPlayers,
  'timerSeconds': instance.timerSeconds,
  'status': instance.status,
  'createdAt': instance.createdAt,
  'matchId': instance.matchId,
  'hostDisconnectedAt': instance.hostDisconnectedAt,
  'players': instance.players,
  'rounds': instance.rounds,
  'categories': instance.categories,
  'runtimeType': instance.$type,
};
