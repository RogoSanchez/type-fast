/// Semilla de una partida LAN difundida por el HOST cuando pulsa "Iniciar".
///
/// El host genera la lista de palabras (paridad entre jugadores) y la entrega
/// junto con el `matchId`; los clientes arrancan la pantalla de juego con este
/// contenido y empiezan a reportar progreso.
class LanMatchSession {
  const LanMatchSession({
    required this.matchId,
    required this.mode,
    required this.durationSeconds,
    this.wordList = const [],
    this.dictDirection = 'es-en',
    this.category = '',
    this.rounds = 5,
    this.categories = const [],
    this.duelRounds = const [],
  });

  final String matchId;
  final String mode; // 'duel' | 'sprint' | 'basta'
  final int durationSeconds;
  final List<String> wordList;
  final String dictDirection;
  final String category;

  /// Número de rondas de la partida (modo basta).
  final int rounds;

  /// Categorías de la ronda de basta.
  final List<String> categories;

  /// Rondas del Duelo de Traducción ya generadas por el host
  /// (`TranslationRound.toJson()`), para que todos los dispositivos jueguen
  /// exactamente la misma secuencia de palabras (paridad, igual que `wordList`).
  final List<Map<String, dynamic>> duelRounds;

  Map<String, dynamic> toJson() => {
        'matchId': matchId,
        'mode': mode,
        'durationSeconds': durationSeconds,
        'wordList': wordList,
        'dictDirection': dictDirection,
        'category': category,
        'rounds': rounds,
        'categories': categories,
        'duelRounds': duelRounds,
      };

  factory LanMatchSession.fromJson(Map<String, dynamic> json) =>
      LanMatchSession(
        matchId: json['matchId'] as String? ?? '',
        mode: json['mode'] as String? ?? 'sprint',
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 60,
        wordList: (json['wordList'] as List? ?? const [])
            .whereType<String>()
            .toList(),
        dictDirection: json['dictDirection'] as String? ?? 'es-en',
        category: json['category'] as String? ?? '',
        rounds: (json['rounds'] as num?)?.toInt() ?? 5,
        categories: (json['categories'] as List? ?? const [])
            .whereType<String>()
            .toList(),
        duelRounds: (json['duelRounds'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList(),
      );
}