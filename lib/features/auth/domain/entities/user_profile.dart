import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Usuario autenticado actualmente.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String displayName,
    @Default('default') String avatarId,
    @Default(false) bool isGuest,
    @Default(0) int coins,
    @Default({'default'}) Set<String> unlockedAvatarIds,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  const UserProfile._();

  bool get isLogged => !isGuest;
}