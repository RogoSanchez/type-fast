import 'lan_player.dart';

/// Estado autoritativo de una sala LAN. El HOST es dueño de este snapshot y lo
/// difunde a todos los clientes (análogo al nodo `rooms/{id}` de Firebase,
/// pero sin servidor en la nube).
class LanRoom {
  const LanRoom({
    required this.id,
    required this.code,
    required this.hostDeviceId,
    required this.hostName,
    required this.mode,
    required this.maxPlayers,
    required this.timerSeconds,
    this.visibility = 'private',
    this.status = 'lobby',
    this.matchId,
    this.players = const [],
    this.dictDirection = 'es-en',
    this.category = '',
    this.rounds = 5,
    this.categories = const [],
  });

  final String id;
  final String code;
  final String hostDeviceId;
  final String hostName;
  final String mode; // 'duel' | 'sprint' | 'basta'
  final int maxPlayers;
  final int timerSeconds;
  final String visibility;
  final String status; // 'lobby' | 'starting' | 'closed'
  final String? matchId;
  final List<LanPlayer> players;

  /// Dirección del diccionario del modo Duelo (clave estable `es-en`/`en-es`).
  final String dictDirection;

  /// Categoría del diccionario elegida por el host (`''` = todas).
  final String category;

  /// Número de rondas de la partida (modo basta).
  final int rounds;

  /// Categorías de la ronda de basta (las fija el host al crear la sala).
  final List<String> categories;

  int get playersCount => players.length;

  LanPlayer? get host => players.firstWhereOrNull((p) => p.isHost);

  bool get isFull => players.length >= maxPlayers;

  bool get allReady =>
      players.isNotEmpty && players.every((p) => p.ready);

  LanRoom copyWith({
    String? status,
    String? matchId,
    List<LanPlayer>? players,
  }) {
    return LanRoom(
      id: id,
      code: code,
      hostDeviceId: hostDeviceId,
      hostName: hostName,
      mode: mode,
      maxPlayers: maxPlayers,
      timerSeconds: timerSeconds,
      visibility: visibility,
      status: status ?? this.status,
      matchId: matchId ?? this.matchId,
      players: players ?? this.players,
      dictDirection: dictDirection,
      category: category,
      rounds: rounds,
      categories: categories,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'hostDeviceId': hostDeviceId,
        'hostName': hostName,
        'mode': mode,
        'maxPlayers': maxPlayers,
        'timerSeconds': timerSeconds,
        'visibility': visibility,
        'status': status,
        'matchId': matchId,
        'players': players.map((p) => p.toJson()).toList(),
        'dictDirection': dictDirection,
        'category': category,
        'rounds': rounds,
        'categories': categories,
      };

  factory LanRoom.fromJson(Map<String, dynamic> json) => LanRoom(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        hostDeviceId: json['hostDeviceId'] as String? ?? '',
        hostName: json['hostName'] as String? ?? '',
        mode: json['mode'] as String? ?? 'sprint',
        maxPlayers: (json['maxPlayers'] as num?)?.toInt() ?? 2,
        timerSeconds: (json['timerSeconds'] as num?)?.toInt() ?? 60,
        visibility: json['visibility'] as String? ?? 'private',
        status: json['status'] as String? ?? 'lobby',
        matchId: json['matchId'] as String?,
        players: (json['players'] as List? ?? const [])
            .whereType<Map>()
            .map((m) => LanPlayer.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        dictDirection: json['dictDirection'] as String? ?? 'es-en',
        category: json['category'] as String? ?? '',
        rounds: (json['rounds'] as num?)?.toInt() ?? 5,
        categories: (json['categories'] as List? ?? const [])
            .whereType<String>()
            .toList(),
      );
}

extension _FirstWhereOrNull<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}