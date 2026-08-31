import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/player_state.dart';
import '../../offline/application/offline_providers.dart';
import '../../offline/application/offline_room_controller.dart';
import 'basta_controller.dart';

/// Una celda de la tabla de corrección: la palabra de un jugador en una
/// categoría, con su estado de veto ya resuelto.
@immutable
class CorrectionRowData {
  const CorrectionRowData({
    required this.playerId,
    required this.playerName,
    required this.word,
    required this.hasWord,
    required this.isMe,
    required this.vetoed,
    required this.vetoCount,
    required this.canVeto,
  });

  final String playerId;
  final String playerName;

  /// Palabra escrita, o cadena vacía si no respondió.
  final String word;

  final bool hasWord;
  final bool isMe;

  /// El jugador local ya votó vetar esta palabra.
  final bool vetoed;

  /// Cuántos jugadores votaron vetarla (contador "X/Y").
  final int vetoCount;

  /// Se puede votar: hay palabra y no es una práctica en solitario.
  final bool canVeto;
}

/// Tabla de corrección completa, ya resuelta para práctica, LAN y online.
@immutable
class BastaCorrectionView {
  const BastaCorrectionView({
    required this.categories,
    required this.rowsByCategory,
    required this.playerCount,
  });

  final List<String> categories;

  /// Filas por categoría, en el orden de los jugadores.
  final Map<String, List<CorrectionRowData>> rowsByCategory;

  final int playerCount;
}

/// Resuelve la tabla de corrección de basta.
///
/// Antes, el builder de cada fila hacía `ref.read` de tres providers y
/// desempaquetaba a mano el mapa crudo `answersByPlayer` de LAN — una vez por
/// cada jugador y categoría. Aquí se calcula una sola vez.
///
/// Requiere el nombre localizado del jugador local ("Tú" en práctica), que
/// solo la UI conoce: por eso se pasa como parámetro.
final bastaCorrectionRowsProvider =
    Provider.family<BastaCorrectionView, String>((ref, myLabel) {
  final state = ref.watch(bastaControllerProvider);
  final offline = ref.watch(offlineRoomControllerProvider);
  final myUid = ref.watch(currentUserProvider).value?.id;

  final isPractice = state.isPractice;
  final isLan = offline.matchSession?.mode == 'basta';
  final myDeviceId =
      ref.watch(deviceIdentityProvider).value?.deviceId ?? myUid;

  final match = isPractice || isLan ? null : ref.watch(activeMatchProvider).value;
  final bMatch = match is BastaMatch ? match : null;

  // Jugadores de la tabla. En práctica es uno solo (uno mismo); en LAN salen
  // de la sala local; en online, del nodo.
  final players = <({String id, String name})>[
    if (isPractice)
      (id: myUid ?? 'local', name: myLabel)
    else if (isLan)
      for (final p in offline.room?.players ?? const [])
        (id: p.deviceId, name: p.displayName)
    else
      for (final e in bMatch?.players.entries ?? const <MapEntry<String, PlayerState>>[])
        (
          id: e.key,
          name: e.value.displayName.isEmpty ? e.key : e.value.displayName,
        ),
  ];

  final playerCount = isLan
      ? (offline.room?.players.length ?? players.length)
      : (bMatch?.players.length ?? players.length);

  final notifier = ref.read(bastaControllerProvider.notifier);
  final lanState = offline.bastaState;

  /// Respuestas de un jugador según el transporte.
  Map<String, String> wordsOf(String playerId) {
    if (isPractice) return state.answers;
    if (isLan) {
      final agg = lanState?['answersByPlayer'] as Map?;
      final own = agg?[playerId];
      if (own is Map) {
        return Map<String, String>.from(
          own.map((k, v) => MapEntry(k.toString(), v.toString())),
        );
      }
      // Las propias todavía no volvieron agregadas del host.
      if (playerId == myDeviceId) return state.answers;
      return const <String, String>{};
    }
    return bMatch?.answers[playerId] ?? const <String, String>{};
  }

  final rowsByCategory = <String, List<CorrectionRowData>>{};
  for (final category in state.categories) {
    rowsByCategory[category] = [
      for (final player in players)
        () {
          final word = wordsOf(player.id)[category] ?? '';
          final hasWord = word.trim().isNotEmpty;
          final isLanMatch = isLan && !isPractice;

          return CorrectionRowData(
            playerId: player.id,
            playerName: player.name,
            word: word,
            hasWord: hasWord,
            isMe: isLan ? player.id == myDeviceId : player.id == myUid,
            vetoed: isLanMatch
                ? notifier.isVetoed(
                    player.id, category, word, myDeviceId ?? myUid ?? '')
                : !isPractice &&
                    bMatch?.vetoes[player.id]?[category]?[word]
                            ?.containsKey(myUid) ==
                        true,
            vetoCount: isPractice
                ? 0
                : isLan
                    ? notifier.lanVetoCount(player.id, category, word)
                    : (bMatch?.vetoes[player.id]?[category]?[word]?.length ?? 0),
            // Cualquiera puede vetar cuantas palabras quiera, incluidas las
            // propias (el toggle lo gestiona `BastaController.vetoWord`). En
            // práctica no hay nada que vetar: un solo jugador, sin nodo.
            canVeto: !isPractice && hasWord,
          );
        }(),
    ];
  }

  return BastaCorrectionView(
    categories: state.categories,
    rowsByCategory: rowsByCategory,
    playerCount: playerCount,
  );
});
