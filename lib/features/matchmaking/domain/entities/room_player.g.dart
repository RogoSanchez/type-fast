// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_player.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoomPlayer _$RoomPlayerFromJson(Map<String, dynamic> json) => _RoomPlayer(
  uid: json['uid'] as String,
  displayName: json['displayName'] as String,
  avatarId: json['avatarId'] as String? ?? 'default',
  isHost: json['isHost'] as bool,
  ready: json['ready'] as bool? ?? false,
  joinedAt: (json['joinedAt'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$RoomPlayerToJson(_RoomPlayer instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'displayName': instance.displayName,
      'avatarId': instance.avatarId,
      'isHost': instance.isHost,
      'ready': instance.ready,
      'joinedAt': instance.joinedAt,
    };
