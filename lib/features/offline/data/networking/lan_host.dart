import 'dart:async';
import 'dart:io';

import 'package:network_info_plus/network_info_plus.dart';

import 'lan_advertiser.dart';
import 'lan_message.dart';

/// Anfitrión del modo LAN: levanta un servidor WebSocket en la IP local,
/// lo anuncia por mDNS y enruta los mensajes de los clientes.
///
/// Es el **nodo autoritativo** de la sala local (análogo a `rooms/{id}` en
/// Firebase, pero sin servidor en la nube). Expone un stream de eventos
/// (`connect`/`disconnect`/mensajes) y permite difundir snapshots a todos.
class LanHost {
  final LanAdvertiser _advertiser = LanAdvertiser();
  HttpServer? _server;
  final Map<String, WebSocket> _clients = {};
  int _connSeq = 0;
  String? _localIp;
  int? _port;
  bool _running = false;

  final StreamController<LanMessage> _events =
      StreamController<LanMessage>.broadcast();

  /// Eventos del host: `__peer_connected`, `__peer_disconnected` y los
  /// mensajes `LanMessage` enviados por los clientes (con `connId` inyectado).
  Stream<LanMessage> get events => _events.stream;

  bool get running => _running;
  int? get port => _port;
  String? get localIp => _localIp;
  int get clientCount => _clients.length;

  Future<void> start({
    required String roomId,
    required String roomCode,
    required String hostName,
    required String mode,
    required int maxPlayers,
    required int timerSeconds,
    String visibility = 'private',
  }) async {
    await stop();
    // Quemar el puerto 0 → el sistema asigna uno libre, que luego se anuncia.
    _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    _port = _server!.port;
    _server!.listen(_handleHttpRequest, onError: (_) {}, cancelOnError: true);
    _localIp = await _findLocalIp();
    await _advertiser.start(LanServiceInfo(
      roomId: roomId,
      roomCode: roomCode,
      hostName: hostName,
      mode: mode,
      maxPlayers: maxPlayers,
      timerSeconds: timerSeconds,
      visibility: visibility,
      port: _port!,
      ip: _localIp,
    ));
    _running = true;
  }

  Future<void> _handleHttpRequest(HttpRequest request) async {
    if (WebSocketTransformer.isUpgradeRequest(request)) {
      WebSocket ws;
      try {
        ws = await WebSocketTransformer.upgrade(request);
      } catch (_) {
        return;
      }
      final connId = 'c${_connSeq++}';
      _clients[connId] = ws;
      _events.add(LanMessage(type: '__peer_connected', connId: connId));
      ws.listen(
        (data) {
          if (data is String) {
            final msg = LanMessage.decode(data);
            if (msg != null) _events.add(msg.copyWith(connId: connId));
          }
        },
        onDone: () => _removeClient(connId),
        onError: (_) => _removeClient(connId),
        cancelOnError: true,
      );
    } else {
      request.response
        ..statusCode = HttpStatus.notFound
        ..write('TypeFast LAN');
      await request.response.close();
    }
  }

  void _removeClient(String connId) {
    if (_clients.remove(connId) != null) {
      _events.add(LanMessage(type: '__peer_disconnected', connId: connId));
    }
  }

  /// Envía un mensaje a todos los clientes conectados.
  Future<void> broadcast(LanMessage msg) async {
    final encoded = msg.encode();
    for (final ws in _clients.values) {
      try {
        ws.add(encoded);
      } catch (_) {}
    }
  }

  Future<void> sendTo(String connId, LanMessage msg) async {
    final ws = _clients[connId];
    if (ws == null) return;
    try {
      ws.add(msg.encode());
    } catch (_) {}
  }

  Future<void> stop() async {
    _running = false;
    await _advertiser.stop();
    for (final ws in _clients.values) {
      try {
        await ws.close();
      } catch (_) {}
    }
    _clients.clear();
    try {
      await _server?.close(force: true);
    } catch (_) {}
    _server = null;
    _port = null;
    _localIp = null;
  }

  /// IP local para mostrar/depurar y anunciar en TXT para conexión directa.
  Future<String?> _findLocalIp() async {
    try {
      final ip = await NetworkInfo().getWifiIP();
      if (ip != null && ip.isNotEmpty && !ip.startsWith('127.')) return ip;
    } catch (_) {}
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );
      // Preferir 192.168.x.x / 10.x.x.x / 172.16-31.x.x (redes WiFi/hotspot)
      for (final ni in interfaces) {
        for (final addr in ni.addresses) {
          if (addr.isLoopback || addr.rawAddress.length != 4) continue;
          final ip = addr.address;
          if (ip.startsWith('192.168.') || ip.startsWith('10.') || ip.startsWith('172.')) {
            return ip;
          }
        }
      }
      // Fallback: cualquier IPv4 no loopback
      for (final ni in interfaces) {
        for (final addr in ni.addresses) {
          if (!addr.isLoopback && addr.rawAddress.length == 4) {
            return addr.address;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  void dispose() {
    stop();
    _events.close();
  }
}