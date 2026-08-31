import 'dart:convert';

/// Sobre encapsulado de los mensajes del modo LAN (host ↔ clientes).
///
/// Transporte vía WebSocket por JSON. [type] identifica el verbo del protocolo
/// (`hello`, `join`, `lobby`, `ready`, `settings`, `start`, `match`, `progress`,
/// `result`, `leave`, …) y `data` lleva el payload arbitrario. El host inyecta
/// `connId` (id de la conexión origen) en los mensajes entrantes.
class LanMessage {
  LanMessage({required this.type, this.data = const {}, this.connId});

  final String type;
  final Map<String, dynamic> data;

  /// Id de la conexión que originó el mensaje (lo rellena el host al
  /// enrutar); null en mensajes salientes que aún no van por el socket.
  final String? connId;

  LanMessage copyWith({Map<String, dynamic>? data, String? connId}) =>
      LanMessage(type: type, data: data ?? this.data, connId: connId);

  String encode() => jsonEncode({'type': type, 'data': data});

  static LanMessage? decode(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final typeRaw = map['type'];
      if (typeRaw is! String) return null;
      final dataRaw = map['data'];
      return LanMessage(
        type: typeRaw,
        data: dataRaw is Map
            ? Map<String, dynamic>.from(dataRaw)
            : <String, dynamic>{},
      );
    } catch (_) {
      return null;
    }
  }
}

/// Puerta de enlace mDNS que anuncia/descubre salas LAN.
class LanServiceInfo {
  const LanServiceInfo({
    required this.roomId,
    required this.roomCode,
    required this.hostName,
    required this.mode,
    required this.maxPlayers,
    required this.timerSeconds,
    required this.port,
    this.visibility = 'private',
    this.ip,
  });

  static const serviceType = '_typefast._tcp';

  final String roomId;
  final String roomCode;
  final String hostName;
  final String mode;
  final int maxPlayers;
  final int timerSeconds;
  final int port;
  final String visibility;

  /// IP IPv4 del host en la LAN (para conectar sin depender de .local).
  final String? ip;

  int get playersCount => 1; // el host es siempre el primer jugador

  Map<String, String> get attributes => {
        'roomId': roomId,
        'code': roomCode,
        'host': hostName,
        'mode': mode,
        'max': '$maxPlayers',
        'timer': '$timerSeconds',
        'port': '$port',
        'vis': visibility,
        if (ip != null && ip!.isNotEmpty) 'ip': ip!,
      };

  static String? attr(Map<Object?, Object?> attributes, String key) {
    final v = attributes[key];
    return v?.toString();
  }
}