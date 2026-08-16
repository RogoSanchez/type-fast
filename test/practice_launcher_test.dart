import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/core/utils/word_bank.dart';
import 'package:type_fast/features/matchmaking/application/practice_config.dart';
import 'package:type_fast/features/matchmaking/application/practice_launcher.dart';

const _practiceWordsJson =
    '["hola","mundo","tecla","veloz","isla","luna","gato","perro","casa","sol"]';

const _duelDictJson = '''
{
  "verbos": { "correr": "run", "saltar": "jump, leap" },
  "sustantivos": { "casa": "house, home", "sol": "sun" }
}''';

void main() {
  group('toTranslationRounds', () {
    test('mapea TranslationQuestion -> TranslationRound conservando campos', () {
      final rounds = toTranslationRounds(const [
        TranslationQuestion(
          prompt: 'casa',
          answers: ['house', 'home'],
          category: 'sustantivos',
        ),
      ]);
      expect(rounds, hasLength(1));
      expect(rounds.first.prompt, 'casa');
      expect(rounds.first.answers, ['house', 'home']);
      expect(rounds.first.category, 'sustantivos');
      expect(rounds.first.accepts('HOME'), isTrue); // multi-respuesta intacta
    });
  });

  group('buildSprintWords', () {
    test('devuelve palabras únicas del WordBank', () async {
      final bank = WordBank(loader: () async => _practiceWordsJson);
      final words = await buildSprintWords(
        bank,
        const PracticeConfig(timerSeconds: 60),
      );
      expect(words, isNotEmpty);
      expect(words.length, words.toSet().length); // sin repetir
    });

    test('devuelve fallback si el diccionario está vacío', () async {
      final bank = WordBank(loader: () async => '[]');
      final words = await buildSprintWords(
        bank,
        const PracticeConfig(timerSeconds: 60),
      );
      expect(words, isNotEmpty);
    });
  });

  group('buildDuelRounds', () {
    test('respeta la dirección elegida', () async {
      final directions = <TranslationDirection>[];
      final dict = TranslationDictionary(
        loader: (dir) async {
          directions.add(dir);
          return _duelDictJson;
        },
        random: Random(1),
      );
      final rounds = await buildDuelRounds(
        dict,
        const PracticeConfig(
          timerSeconds: 30,
          direction: TranslationDirection.enToEs,
        ),
      );
      expect(rounds, isNotEmpty);
      expect(directions, contains(TranslationDirection.enToEs));
    });

    test('respeta la categoría: todas las rondas son de esa categoría', () async {
      final dict = TranslationDictionary(
        loader: (_) async => _duelDictJson,
        random: Random(1),
      );
      final rounds = await buildDuelRounds(
        dict,
        const PracticeConfig(
          timerSeconds: 30,
          direction: TranslationDirection.esToEn,
          category: 'verbos',
        ),
      );
      expect(rounds, isNotEmpty);
      expect(rounds.every((r) => r.category == 'verbos'), isTrue);
    });
  });
}