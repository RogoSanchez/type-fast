import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/domain/entities/match.dart';

/// `true` cuando ya se puede mostrar el resultado del duelo: el servidor
/// resolvió la partida (`status == 'finished'`, con ganador o empate) o
/// todos los demás jugadores reportaron `finished`. Mientras un rival siga
/// jugando, el duelo espera.
///
/// Función pura: la regla no depende ni de Riverpod ni de la pantalla.
bool canShowDuelResult(Match? match, String? myUid) {
  if (match == null || myUid == null) return false;
  if (match.status == 'finished') return true;
  final others = match.players.entries.where((e) => e.key != myUid);
  return others.every((e) => e.value.finished);
}

/// Gate de resultado de la partida online en curso.
///
/// Se deriva de [activeMatchProvider] (no de un `ref.listen`) para que valga
/// también con el **primer** snapshot: si el rival ya había terminado antes de
/// que yo acabase, el stream puede no volver a emitir y la espera se colgaría.
///
/// La pantalla **solo debe observarlo en modo online**: en práctica y en LAN
/// no hay nodo que mirar.
final duelCanShowResultProvider = Provider<bool>((ref) {
  final match = ref.watch(activeMatchProvider).value;
  final myUid = ref.watch(currentUserProvider).value?.id;
  return canShowDuelResult(match, myUid);
});
