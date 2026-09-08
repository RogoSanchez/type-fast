import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'offline_room_controller.dart';

/// Una fila del podio LAN, ya decodificada del mensaje crudo del host.
@immutable
class LanPodiumEntry {
  const LanPodiumEntry({
    required this.deviceId,
    required this.displayName,
    required this.avatarId,
    required this.score,
    required this.wpm,
    required this.errors,
    required this.isWinner,
  });

  final String deviceId;
  final String displayName;
  final String? avatarId;
  final int score;
  final double wpm;
  final int errors;
  final bool isWinner;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LanPodiumEntry &&
            deviceId == other.deviceId &&
            displayName == other.displayName &&
            avatarId == other.avatarId &&
            score == other.score &&
            wpm == other.wpm &&
            errors == other.errors &&
            isWinner == other.isWinner;
  }

  @override
  int get hashCode => Object.hash(
        deviceId,
        displayName,
        avatarId,
        score,
        wpm,
        errors,
        isWinner,
      );
}

/// Resultado LAN completo, tipado.
@immutable
class LanResultView {
  const LanResultView({
    required this.entries,
    required this.isBasta,
    required this.isDraw,
    required this.winnerName,
    required this.winnerScore,
    required this.winnerWpm,
  });

  /// Jugadores ordenados por puntaje, de mayor a menor.
  final List<LanPodiumEntry> entries;

  /// Basta no tiene WPM ni errores: el podio muestra solo puntos.
  final bool isBasta;

  /// `true` cuando el primer puesto quedó empatado (dos o más `isWinner`).
  final bool isDraw;

  final String winnerName;
  final int winnerScore;
  final double winnerWpm;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LanResultView &&
            isBasta == other.isBasta &&
            isDraw == other.isDraw &&
            winnerName == other.winnerName &&
            winnerScore == other.winnerScore &&
            winnerWpm == other.winnerWpm &&
            listEquals(entries, other.entries);
  }

  @override
  int get hashCode => Object.hash(
        isBasta,
        isDraw,
        winnerName,
        winnerScore,
        winnerWpm,
        Object.hashAll(entries),
      );
}

/// Decodifica el resultado autoritativo que difunde el host.
///
/// El mensaje llega como un `Map` sin tipar; antes cada acceso, el orden del
/// podio y los cruces por `deviceId` se resolvían dentro del `build()` de la
/// pantalla.
final lanResultViewProvider = Provider<LanResultView?>((ref) {
  final offline = ref.watch(offlineRoomControllerProvider);
  final result = offline.gameResult;
  if (result == null) return null;

  // Basta se detecta por `mode`, con fallback a la sesión LAN activa por si el
  // mensaje llegó sin ese campo.
  final isBasta =
      result['mode'] == 'basta' || offline.matchSession?.mode == 'basta';

  final winnerId = result['winnerId'] as String?;
  final winnerIds = (result['winnerIds'] as List?)?.cast<String>() ??
      (winnerId == null ? const <String>[] : [winnerId]);
  final players = offline.room?.players;

  final finalScores = (result['finalScores'] as Map?)
          ?.map((k, v) => MapEntry(k.toString(), (v as num).toInt())) ??
      const <String, int>{};
  final finalStats = (result['finalStats'] as Map?) ?? offline.liveState;

  String nameFor(String deviceId) =>
      players
          ?.where((p) => p.deviceId == deviceId)
          .map((p) => p.displayName)
          .firstOrNull ??
      (finalStats[deviceId]?['displayName'] as String?) ??
      deviceId;

  String? avatarFor(String deviceId) => players
      ?.where((p) => p.deviceId == deviceId)
      .map((p) => p.avatarId)
      .firstOrNull;

  final sorted = finalScores.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final entries = [
    for (final e in sorted)
      () {
        final stats = finalStats[e.key] as Map? ?? const {};
        return LanPodiumEntry(
          deviceId: e.key,
          displayName: nameFor(e.key),
          avatarId: avatarFor(e.key),
          score: e.value,
          wpm: (stats['wpm'] as num?)?.toDouble() ?? 0,
          errors: (stats['errors'] as num?)?.toInt() ?? 0,
          isWinner: winnerIds.contains(e.key),
        );
      }(),
  ];

  final winnerStats =
      winnerId == null ? const {} : (finalStats[winnerId] as Map? ?? const {});

  return LanResultView(
    entries: entries,
    isBasta: isBasta,
    isDraw: winnerIds.length > 1,
    winnerName: result['winnerName'] as String? ??
        (winnerId == null ? null : nameFor(winnerId)) ??
        '—',
    winnerScore: winnerId == null ? 0 : (finalScores[winnerId] ?? 0),
    winnerWpm: (winnerStats['wpm'] as num?)?.toDouble() ?? 0,
  );
});
