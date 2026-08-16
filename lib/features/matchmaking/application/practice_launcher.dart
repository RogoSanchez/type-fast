import '../../../core/utils/translation_dictionary.dart';
import '../../../core/utils/word_bank.dart';
import '../domain/entities/translation_round.dart';
import 'practice_config.dart';

/// Convierte preguntas del diccionario en rondas de juego.
///
/// Es el mapeo compartido por el modo online (`FirebaseMatchRepository`) y el
/// modo práctica, para que ambos evolucionen juntos y no diverjan.
List<TranslationRound> toTranslationRounds(
  List<TranslationQuestion> questions,
) =>
    questions
        .map(
          (q) => TranslationRound(
            prompt: q.prompt,
            answers: q.answers,
            category: q.category,
          ),
        )
        .toList();

/// Genera las palabras del modo Sprint para una sesión de práctica. Devuelve
/// siempre una lista no vacía (fallback si el diccionario está vacío).
Future<List<String>> buildSprintWords(WordBank bank, PracticeConfig cfg) async {
  final words = await bank.randomWords(40);
  return words.isEmpty ? const ['hola', 'mundo', 'tecla', 'veloz'] : words;
}

/// Genera las rondas del modo Duelo para una sesión de práctica, respetando la
/// dirección y categoría de [cfg].
Future<List<TranslationRound>> buildDuelRounds(
  TranslationDictionary dict,
  PracticeConfig cfg,
) async {
  final questions = await dict.randomQuestions(
    cfg.direction,
    category: cfg.category.isEmpty ? null : cfg.category,
    count: 24,
  );
  return toTranslationRounds(questions);
}