import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/translation_dictionary.dart';

part 'translation_round.freezed.dart';
part 'translation_round.g.dart';

/// Una ronda del Duelo de Traducción: la palabra que se muestra y todas las
/// respuestas válidas aceptadas, generada con el diccionario de la dirección
/// elegida. Se persiste dentro del `Match` para que ambos jugadores reciban la
/// misma secuencia de preguntas (paridad del modo, igual que `wordList`).
@freezed
abstract class TranslationRound with _$TranslationRound {
  const factory TranslationRound({
    required String prompt,
    @Default(<String>[]) List<String> answers,
    @Default('') String category,
  }) = _TranslationRound;

  const TranslationRound._();

  /// Comprueba si [input], normalizada, es una de las respuestas válidas.
  bool accepts(String input) {
    final normalized = TranslationDictionary.normalize(input);
    if (normalized.isEmpty) return false;
    return answers.any(
      (a) => TranslationDictionary.normalize(a) == normalized,
    );
  }

  factory TranslationRound.fromJson(Map<String, dynamic> json) =>
      _$TranslationRoundFromJson(json);
}