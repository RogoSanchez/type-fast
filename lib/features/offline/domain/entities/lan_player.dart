/// Jugador dentro de una sala LAN. La identidad SIEMPRE es la local.
class LanPlayer {
  const LanPlayer({
    required this.deviceId,
    required this.displayName,
    required this.avatarId,
    this.isHost = false,
    this.ready = false,
    required this.joinedAt,
  });

  final String deviceId;
  final String displayName;
  final String avatarId;
  final bool isHost;
  final bool ready;
  final int joinedAt;

  LanPlayer copyWith({bool? ready, bool? isHost}) {
    return LanPlayer(
      deviceId: deviceId,
      displayName: displayName,
      avatarId: avatarId,
      isHost: isHost ?? this.isHost,
      ready: ready ?? this.ready,
      joinedAt: joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'displayName': displayName,
        'avatarId': avatarId,
        'isHost': isHost,
        'ready': ready,
        'joinedAt': joinedAt,
      };

  factory LanPlayer.fromJson(Map<String, dynamic> json) => LanPlayer(
        deviceId: json['deviceId'] as String? ?? '',
        displayName: json['displayName'] as String? ?? '',
        avatarId: json['avatarId'] as String? ?? 'default',
        isHost: json['isHost'] as bool? ?? false,
        ready: json['ready'] as bool? ?? false,
        joinedAt: (json['joinedAt'] as num?)?.toInt() ?? 0,
      );
}