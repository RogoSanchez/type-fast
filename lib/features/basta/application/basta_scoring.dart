import 'package:type_fast/core/utils/translation_dictionary.dart';

/// Una palabra escrita por [playerId] en [category] durante una ronda de Basta.
class BastaSubmission {
  const BastaSubmission({
    required this.playerId,
    required this.category,
    required this.word,
  });

  final String playerId;
  final String category;
  final String word;
}

/// Resultado de puntuar una ronda de Basta.
class BastaScoringResult {
  const BastaScoringResult({
    required this.totalByPlayer,
    required this.breakdown,
    required this.annulledWords,
    required this.sharedWords,
    required this.uniqueWords,
  });

  /// playerId -> puntos totales de la ronda.
  final Map<String, int> totalByPlayer;

  /// playerId -> categoría -> puntos de esa categoría.
  final Map<String, Map<String, int>> breakdown;

  /// Palabras normalizadas que quedaron anuladas por veto mayoritario.
  final Set<String> annulledWords;

  /// Palabras normalizadas que aparecieron en 2+ jugadores de la misma
  /// categoría (valen 5 pts cada una).
  final Set<String> sharedWords;

  /// Palabras normalizadas que aparecieron en un único jugador de la misma
  /// categoría (valen 10 pts).
  final Set<String> uniqueWords;
}

/// Puntúa una ronda de Basta con la semántica del modo Stop/Tutti Frutti:
///  - Se descartan las palabras vacías (o que quedan vacías al normalizar).
///  - Veto mayoritario: si para una palabra concreta (owner, categoría,
///    palabra) los votantes cumplen `vetos * 2 > playerCount`, la palabra se
///    anula: 0 pts para el dueño y no participa en el emparejado. Cualquier
///    jugador, INCLUIDO el propio dueño, puede vetar la palabra (voz propia
///    contada como un voto más).
///  - Sobre las palabras válidas restantes, por palabra normalizada igual
///    dentro de la misma categoría: 2+ jugadores → 5 pts c/u (compartida);
///    1 solo jugador → 10 pts (única).
///  - Los puntos de ronda de cada jugador son la suma de sus categorías.
///
/// [playerCount] es el número de jugadores de la partida; no tiene valor por
/// defecto porque el umbral del veto depende de él.
BastaScoringResult scoreRound({
  required Map<String, Map<String, String>> answers,

  /// ownerId -> categoría -> palabra -> {voterId: true} (un voto por voterId;
  /// el propio dueño puede votar su palabra).
  required Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes,
  required int playerCount,
}) {
  final totalByPlayer = <String, int>{};
  final breakdown = <String, Map<String, int>>{};
  for (final playerId in answers.keys) {
    totalByPlayer[playerId] = 0;
    breakdown[playerId] = <String, int>{};
  }

  final annulledWords = <String>{};
  final sharedWords = <String>{};
  final uniqueWords = <String>{};

  final categories = <String>{};
  for (final byCategory in answers.values) {
    categories.addAll(byCategory.keys);
  }

  for (final category in categories) {
    final entries = <({String playerId, String word})>[];
    for (final MapEntry(:key, :value) in answers.entries) {
      final raw = value[category];
      if (raw == null) continue;
      final word = _bastaNormalize(raw);
      if (word.isEmpty) continue;
      entries.add((playerId: key, word: word));
    }

    final annulled = <({String playerId, String word})>{};
    for (final entry in entries) {
      final catVetoes = vetoes[entry.playerId]?[category];
      if (catVetoes == null) continue;
      final voters = <String>{};
      for (final MapEntry(:key, :value) in catVetoes.entries) {
        if (_bastaNormalize(key) != entry.word) continue;
        for (final voterId in value.keys) {
          // Todo voto cuenta: también el del propio dueño de la palabra.
          voters.add(voterId);
        }
      }
      if (voters.length * 2 > playerCount) {
        annulled.add((playerId: entry.playerId, word: entry.word));
        annulledWords.add(entry.word);
      }
    }

    final groups = <String, List<String>>{};
    for (final entry in entries) {
      if (annulled.contains((playerId: entry.playerId, word: entry.word))) {
        continue;
      }
      groups.putIfAbsent(entry.word, () => []).add(entry.playerId);
    }

    for (final MapEntry(:key, :value) in groups.entries) {
      final word = key;
      final owners = value;
      final isShared = owners.length >= 2;
      final points = isShared ? 5 : 10;
      (isShared ? sharedWords : uniqueWords).add(word);
      for (final owner in owners) {
        breakdown[owner]![category] =
            (breakdown[owner]![category] ?? 0) + points;
      }
    }
  }

  for (final MapEntry(:key, :value) in breakdown.entries) {
    totalByPlayer[key] = value.values.fold(0, (a, b) => a + b);
  }

  return BastaScoringResult(
    totalByPlayer: totalByPlayer,
    breakdown: breakdown,
    annulledWords: annulledWords,
    sharedWords: sharedWords,
    uniqueWords: uniqueWords,
  );
}

/// Normaliza una palabra para el emparejado de Basta.
///
/// Parte de [TranslationDictionary.normalize] (mayúsculas, espacios y signos)
/// y añade el plegado de acentos sobre su salida: ese `normalize` compone el
/// NFC pero conserva las tildes, y en Basta "café" y "cafe" son la misma
/// palabra, así que los diacríticos se descartan antes de comparar.
String _bastaNormalize(String word) {
  final base = TranslationDictionary.normalize(word);
  if (base.isEmpty) return base;
  final sb = StringBuffer();
  for (final ch in base.split('')) {
    sb.write(_accentFold[ch] ?? ch);
  }
  return sb.toString();
}

const Map<String, String> _accentFold = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'ẽ': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ø': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ç': 'c',
  'ý': 'y',
  'ÿ': 'y',
};