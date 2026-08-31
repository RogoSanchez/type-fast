/// Motivo por el que el host todavía no puede iniciar la partida, mostrado
/// como pista bajo el botón "Iniciar" en el lobby (online y LAN).
///
/// Es un enum y no el texto ya traducido porque estas reglas viven en
/// providers, que no tienen acceso a `context.l10n`; la pantalla mapea cada
/// valor a su cadena localizada.
enum LobbyHostHint { none, waitingPlayers, allMustBeReady }

/// Calcula la pista a partir del tamaño mínimo de sala (2) y si todos están
/// listos. Misma regla para salas online y LAN.
LobbyHostHint lobbyHostHint({required int playerCount, required bool allReady}) {
  if (playerCount < 2) return LobbyHostHint.waitingPlayers;
  if (!allReady) return LobbyHostHint.allMustBeReady;
  return LobbyHostHint.none;
}
