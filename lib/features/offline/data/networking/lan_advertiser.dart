import 'package:bonsoir/bonsoir.dart';

import 'lan_message.dart';

/// Anuncia la sala del HOST por mDNS (~Bonjour) para que los clientes de la
/// misma red WiFi la descubran. Usa el tipo `_typefast._tcp`.
class LanAdvertiser {
  BonsoirBroadcast? _broadcast;

  bool get active => _broadcast != null;

  Future<void> start(LanServiceInfo info) async {
    await stop();
    final broadcast = BonsoirBroadcast(
      service: BonsoirService(
        type: LanServiceInfo.serviceType,
        name: 'typefast-${info.roomId}',
        port: info.port,
        attributes: info.attributes,
      ),
    );
    _broadcast = broadcast;
    try {
      // bonsoir exige esperar `ready` antes de `start()`, si no, lanza la
      // aserción "should be ready to start".
      await broadcast.ready;
      await broadcast.start();
    } catch (_) {
      _broadcast = null;
      rethrow;
    }
  }

  Future<void> stop() async {
    final broadcast = _broadcast;
    _broadcast = null;
    if (broadcast == null) return;
    try {
      await broadcast.stop();
    } catch (_) {
      // Best-effort: si no se pudo detener, el proceso se encarga igualmente.
    }
  }
}