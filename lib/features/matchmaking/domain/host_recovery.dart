/// Ventana de gracia para que el host de una sala reconecte tras una caída
/// breve (Camino A) antes de que la sala se dé por perdida.
///
/// Único sitio donde vive este número: antes estaba duplicado entre
/// `FirebaseRoomRepository.hostRecoveryGrace` (que decide si recuperar la
/// sala o borrarla), `lobby_screen._hostGrace` (cuenta atrás que ven los
/// invitados) y `home_screen._RecoverRoomBanner._graceMs` (cuenta atrás que ve
/// el host). Una discrepancia entre ellos haría que, por ejemplo, el invitado
/// viera la sala como recuperable un instante después de que el repositorio
/// ya la hubiera borrado.
const Duration kHostRecoveryGrace = Duration(seconds: 60);

/// `true` si ya pasó la ventana de gracia desde que el host se desconectó.
/// [hostDisconnectedAt] es un timestamp de servidor en milisegundos; `null` o
/// `0` significa que el host nunca se desconectó (nunca expira).
bool isHostGraceExpired(int? hostDisconnectedAt) {
  final at = hostDisconnectedAt ?? 0;
  if (at == 0) return false;
  return DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at)) >
      kHostRecoveryGrace;
}

/// Segundos restantes de la ventana de gracia, para la cuenta atrás visible.
int hostGraceRemainingSeconds(int? hostDisconnectedAt) {
  final at = hostDisconnectedAt ?? 0;
  if (at == 0) return kHostRecoveryGrace.inSeconds;
  final elapsed = DateTime.now().millisecondsSinceEpoch - at;
  final remaining = kHostRecoveryGrace.inSeconds - (elapsed ~/ 1000);
  return remaining.clamp(0, kHostRecoveryGrace.inSeconds);
}
