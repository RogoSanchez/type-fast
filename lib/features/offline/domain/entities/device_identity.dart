/// Identidad LOCAL del dispositivo para el modo fuera de línea (LAN).
///
/// A diferencia del [UserProfile] de Firebase, esta identidad no depende de
/// ningún backend: vive en Hive y sirve para presentarse en las salas de la
/// red local. El `deviceId` se genera una sola vez por instalación; el nombre
/// y el avatar se "heredan" del perfil online cuando hay sesión (Plan A + C).
class DeviceIdentity {
  const DeviceIdentity({
    required this.deviceId,
    required this.displayName,
    required this.avatarId,
  });

  final String deviceId;
  final String displayName;
  final String avatarId;

  bool get hasValidId => deviceId.isNotEmpty;

  DeviceIdentity copyWith({String? displayName, String? avatarId}) {
    return DeviceIdentity(
      deviceId: deviceId,
      displayName: displayName ?? this.displayName,
      avatarId: avatarId ?? this.avatarId,
    );
  }

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'displayName': displayName,
        'avatarId': avatarId,
      };

  factory DeviceIdentity.fromJson(Map<String, dynamic> json) {
    return DeviceIdentity(
      deviceId: json['deviceId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      avatarId: json['avatarId'] as String? ?? 'default',
    );
  }
}