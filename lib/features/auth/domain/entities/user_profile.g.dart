// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  id: json['id'] as String,
  displayName: json['displayName'] as String,
  avatarId: json['avatarId'] as String? ?? 'default',
  isGuest: json['isGuest'] as bool? ?? false,
  coins: (json['coins'] as num?)?.toInt() ?? 0,
  unlockedAvatarIds:
      (json['unlockedAvatarIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toSet() ??
      const {'default'},
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'displayName': instance.displayName,
      'avatarId': instance.avatarId,
      'isGuest': instance.isGuest,
      'coins': instance.coins,
      'unlockedAvatarIds': instance.unlockedAvatarIds.toList(),
    };
