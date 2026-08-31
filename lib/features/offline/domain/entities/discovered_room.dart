/// Sala anunciada por un HOST en la red local, descubierta por mDNS.
///
/// Lleva los datos de presentación de la sala (para el listado) y la
/// dirección del host a la que el cliente se conectará por WebSocket.
class LanDiscoveredRoom {
  const LanDiscoveredRoom({
    required this.roomId,
    required this.roomCode,
    required this.hostName,
    required this.mode,
    required this.maxPlayers,
    required this.timerSeconds,
    required this.port,
    required this.host,
    this.visibility = 'private',
    required this.serviceName,
  });

  final String roomId;
  final String roomCode;
  final String hostName;
  final String mode;
  final int maxPlayers;
  final int timerSeconds;

  /// Puerto del WebSocket del host (el que se anuncia en mDNS).
  final int port;

  /// IP resuelta del host en la LAN.
  final String host;

  final String visibility;

  /// Nombre del servicio mDNS (identidad única para upsert/remover).
  final String serviceName;

  String get wsUrl => 'ws://$host:$port';
}