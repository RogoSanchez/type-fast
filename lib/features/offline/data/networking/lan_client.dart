import 'dart:async';
import 'dart:io';

import '../../domain/entities/discovered_room.dart';
import 'lan_browser.dart';
import 'lan_message.dart';

/// Cliente del modo LAN: escanea salas en la red y se conecta por WebSocket al
/// host elegido. El host es la autoridad; este cliente envía intenciones y
/// recibe snapshots.
class LanClient {
  final LanBrowser _browser = LanBrowser();
  WebSocket? _ws;
  bool _connected = false;
  final StreamController<LanMessage> _messages =
      StreamController<LanMessage>.broadcast();

  /// Mensajes entrantes del host (incluye `__disconnected` al caer).
  Stream<LanMessage> get messages => _messages.stream;

  bool get connected => _connected;

  /// Inicia el escaneo mDNS y devuelve el stream de la lista de salas.
  Future<Stream<List<LanDiscoveredRoom>>> startScan() => _browser.start();

  /// Se conecta al host. Envía `hello` con la identidad ([helloData]) como
  /// primer mensaje para que el host registre al jugador.
  Future<void> connect(String host, int port,
      {Map<String, dynamic> helloData = const {}}) async {
    await disconnect();
    // Sanitizar host: quitar punto final que Bonjour puede añadir (.local.)
    var cleanHost = host.trim();
    if (cleanHost.endsWith('.')) cleanHost = cleanHost.substring(0, cleanHost.length - 1);
    if (cleanHost.isEmpty) throw Exception('Host vacío');
    final ws = await WebSocket.connect(
      'ws://$cleanHost:$port',
    ).timeout(const Duration(seconds: 8));
    _ws = ws;
    _connected = true;
    _ws!.add(LanMessage(type: 'hello', data: helloData).encode());
    _ws!.listen(
      (data) {
        if (data is String) {
          final msg = LanMessage.decode(data);
          if (msg != null) _messages.add(msg);
        }
      },
      onDone: _onClosed,
      onError: (_) => _onClosed(),
      cancelOnError: true,
    );
  }

  void _onClosed() {
    if (_connected) {
      _connected = false;
      _messages.add(LanMessage(type: '__disconnected'));
    }
  }

  Future<void> send(LanMessage msg) async {
    if (_ws == null || !_connected) return;
    try {
      _ws!.add(msg.encode());
    } catch (_) {}
  }

  Future<void> disconnect() async {
    _browser.stop();
    final ws = _ws;
    _ws = null;
    _connected = false;
    if (ws != null) {
      try {
        await ws.close();
      } catch (_) {}
    }
  }

  void dispose() {
    disconnect();
    _messages.close();
  }
}