import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/player_state.dart';

/// Cuántos rivales caben en la clasificación en vivo de la pantalla de juego.
const int kSprintLeaderboardSize = 3;

/// Los rivales de [match] (todos menos [myUid]) ordenados por progreso
/// descendente y recortados a [limit].
///
/// Función pura: es la regla de clasificación del sprint, independiente de
/// Riverpod y de la pantalla.
List<PlayerState> sprintLeaderboard(
  Match? match,
  String? myUid, {
  int limit = kSprintLeaderboardSize,
}) {
  if (match == null) return const [];
  final others = match.players.entries.where((e) => e.key != myUid).toList()
    ..sort((a, b) => b.value.progress.compareTo(a.value.progress));
  return others.take(limit).map((e) => e.value).toList();
}

/// Clasificación en vivo de la partida online en curso.
///
/// La pantalla **solo debe observarlo en modo online**: en práctica y en LAN
/// no hay nodo que mirar y suscribirse a [activeMatchProvider] resucitaría los
/// rivales fantasma de una partida anterior.
final sprintLeaderboardProvider = Provider<List<PlayerState>>((ref) {
  final match = ref.watch(activeMatchProvider).value;
  final myUid = ref.watch(currentUserProvider).value?.id;
  return sprintLeaderboard(match, myUid);
});
