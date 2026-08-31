import 'dart:async';

import 'package:bonsoir/bonsoir.dart';

import '../../domain/entities/discovered_room.dart';
import 'lan_message.dart';

/// Busca las salas anunciadas en la red local por mDNS.
///
/// Expone un stream con la lista **actual** de salas descubiertas (se emite al
/// aparecer/resolverse o desaparecer un servicio). El cliente se conecta a la
/// sala elegida por WebSocket usando la IP/puerto resueltos.
class LanBrowser {
  final Map<String, LanDiscoveredRoom> _rooms = {};
  StreamController<List<LanDiscoveredRoom>>? _controller;
  BonsoirDiscovery? _discovery;
  bool _started = false;

  bool get active => _started;

  /// Inicia el escaneo y devuelve el stream de la lista de salas.
  Future<Stream<List<LanDiscoveredRoom>>> start() async {
    stop();
    _rooms.clear();
    _controller = StreamController<List<LanDiscoveredRoom>>.broadcast();
    final discovery = BonsoirDiscovery(type: LanServiceInfo.serviceType);
    _discovery = discovery;
    try {
      // bonsoir exige esperar `ready` antes de `start()`, si no, lanza la
      // aserción "should be ready to start".
      await discovery.ready;
      // Nos suscribimos al `eventStream` para procesar apariciones/resoluciones
      // y desapariciones de salas.
      discovery.eventStream?.listen(_onEvent);
      await discovery.start();
    } catch (_) {
      stop();
      rethrow;
    }
    _started = true;
    _push();
    return _controller!.stream;
  }

  void _onEvent(BonsoirDiscoveryEvent event) {
    final svc = event.service;
    if (svc == null) return;
    switch (event.type) {
      case BonsoirDiscoveryEventType.discoveryServiceFound:
        // Intentar resolver para obtener host/puerto reales.
        // El servicio ya trae attributes (TXT) así que podemos mostrarlo
        // provisionalmente usando el fallback IP, y luego actualizará en Resolved.
        final pending = _fromService(svc, tryResolve: true);
        if (pending != null) {
          // Si aún no tenemos IP/host, lo guardamos provisional si tiene roomId;
          // se actualizará cuando llegue Resolved.
          // Evitamos duplicar si ya existe la entrada resuelta.
          _rooms.putIfAbsent(svc.name, () => pending);
          _push();
        }
        // Lanzar resolución asíncrona para obtener host/port reales.
        try {
          svc.resolve(_discovery!.serviceResolver);
        } catch (_) {}
        break;
      case BonsoirDiscoveryEventType.discoveryServiceResolved:
        final room = _fromService(svc);
        if (room != null) _rooms[svc.name] = room;
        break;
      case BonsoirDiscoveryEventType.discoveryServiceLost:
      case BonsoirDiscoveryEventType.discoveryServiceResolveFailed:
      case BonsoirDiscoveryEventType.unknown:
        _rooms.remove(svc.name);
        break;
      default:
        break;
    }
    _push();
  }

  LanDiscoveredRoom? _fromService(BonsoirService svc, {bool tryResolve = false}) {
    final a = svc.attributes;
    final roomId = a['roomId'];
    if (roomId == null || roomId.isEmpty) return null;

    // Puerto: preferir svc.port (SRV), fallback TXT 'port'
    int port = svc.port;
    if (port == 0) {
      port = int.tryParse(a['port'] ?? '') ?? 0;
    }
    if (port == 0) return null; // sin puerto no se puede conectar

    // Host: preferir svc.host (Resuelto -> hostname o IP), fallback TXT 'ip'
    String host = '';
    if (svc is ResolvedBonsoirService) {
      host = svc.host ?? '';
    }
    // Si host es .local o vacío, usar IP anunciada en TXT que es la IPv4 directa.
    final ipAttr = a['ip'];
    if (host.isEmpty || host.endsWith('.local') || host.endsWith('.local.')) {
      if (ipAttr != null && ipAttr.isNotEmpty) {
        // Si es .local pero tenemos IP, priorizar IP para WebSocket (más fiable en Android)
        if (host.isEmpty || _isLocalHostname(host)) {
          host = ipAttr;
        }
      }
    }
    // Si aún es .local sin IP y estamos en tryResolve (Found), mantenerlo
    // provisionalmente; se actualizará tras Resolved.
    if (host.isEmpty) {
      if (tryResolve && ipAttr != null && ipAttr.isNotEmpty) {
        host = ipAttr;
      } else if (svc is! ResolvedBonsoirService) {
        // En Found sin host ni IP, aún no podemos conectar pero guardamos
        // para no perder el descubrimiento; el resolve lo completará.
        host = ipAttr ?? '';
        if (host.isEmpty) return null;
      } else {
        return null;
      }
    }

    return LanDiscoveredRoom(
      roomId: roomId,
      roomCode: a['code'] ?? '',
      hostName: a['host'] ?? '',
      mode: a['mode'] ?? 'sprint',
      maxPlayers: int.tryParse(a['max'] ?? '') ?? 2,
      timerSeconds: int.tryParse(a['timer'] ?? '') ?? 60,
      port: port,
      host: host,
      visibility: a['vis'] ?? 'private',
      serviceName: svc.name,
    );
  }

  bool _isLocalHostname(String host) =>
      host.endsWith('.local') || host.endsWith('.local.');

  void _push() {
    final list = _rooms.values.toList()
      ..sort((a, b) => a.hostName.compareTo(b.hostName));
    _controller?.add(list);
  }

  void stop() {
    _started = false;
    final discovery = _discovery;
    _discovery = null;
    if (discovery != null) {
      try {
        discovery.stop();
      } catch (_) {}
    }
    _rooms.clear();
    _controller?.close();
    _controller = null;
  }
}
