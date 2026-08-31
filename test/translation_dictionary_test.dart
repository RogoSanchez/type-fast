import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';

/// Fixture es-en: cubre los tres formatos de valor (string, cadena con comas
/// y array JSON) para validar el parseo escalable.
const _esEnFixture = '''
{
  "verbos": {
    "correr": "run",
    "hablar": "speak, talk"
  },
  "sustantivos": {
    "casa": ["house", "home"],
    "perro": "dog"
  },
  "adjetivos": {
    "grande": "big"
  }
}
''';

const _enEsFixture = '''
{
  "verbos": {
    "run": "correr"
  },
  "sustantivos": {
    "dog": "perro"
  }
}
''';

void main() {
  TranslationDictionary dictionaryWith(
    String Function(TranslationDirection) content,
  ) => TranslationDictionary(loader: (d) async => content(d));

  test(
    'categoryNames devuelve las categorías top-level de forma dinámica',
    () async {
      final dict = dictionaryWith(
        (d) => d == TranslationDirection.esToEn ? _esEnFixture : _enEsFixture,
      );

      expect(await dict.categoryNames(TranslationDirection.esToEn), [
        'verbos',
        'sustantivos',
        'adjetivos',
      ]);
      expect(await dict.categoryNames(TranslationDirection.enToEs), [
        'verbos',
        'sustantivos',
      ]);
    },
  );

  test('parsea valores de tipo string, lista con comas y array JSON', () async {
    final dict = dictionaryWith((d) => _esEnFixture);
    final categories = await dict.load(TranslationDirection.esToEn);

    TranslationQuestion? byPrompt(List<TranslationQuestion> qs, String p) {
      for (final q in qs) {
        if (q.prompt == p) return q;
      }
      return null;
    }

    final verbos = categories.firstWhere((c) => c.name == 'verbos').questions;
    final sustantivos = categories
        .firstWhere((c) => c.name == 'sustantivos')
        .questions;

    // String simple.
    expect(byPrompt(verbos, 'correr')?.answers, ['run']);
    // Cadena con comas → lista.
    expect(byPrompt(verbos, 'hablar')?.answers, ['speak', 'talk']);
    // Array JSON → lista.
    expect(byPrompt(sustantivos, 'casa')?.answers, ['house', 'home']);
    expect(byPrompt(sustantivos, 'casa')?.isMultiAnswer, isTrue);
  });

  test(
    'accepts acepta cualquiera de las respuestas y normaliza input',
    () async {
      final dict = dictionaryWith((d) => _esEnFixture);
      final verbos = (await dict.load(
        TranslationDirection.esToEn,
      )).firstWhere((c) => c.name == 'verbos').questions;
      final hablar = verbos.firstWhere((q) => q.prompt == 'hablar');

      // Cualquiera de las respuestas del listado vale.
      expect(hablar.accepts('speak'), isTrue);
      expect(hablar.accepts('talk'), isTrue);
      // Mayúsculas, espacios y signos se normalizan.
      expect(hablar.accepts('  SPEAK! '), isTrue);
      // Una palabra fuera de la lista no.
      expect(hablar.accepts('say'), isFalse);
    },
  );

  test('randomQuestion respeta el filtro de categoría', () async {
    final dict = dictionaryWith((d) => _esEnFixture);

    for (var i = 0; i < 50; i++) {
      final q = await dict.randomQuestion(
        TranslationDirection.esToEn,
        category: 'sustantivos',
      );
      expect(q, isNotNull);
      expect(q!.category, 'sustantivos');
    }
  });

  test('randomQuestions genera count preguntas distintas', () async {
    final dict = dictionaryWith((d) => _esEnFixture);
    final qs = await dict.randomQuestions(
      TranslationDirection.esToEn,
      category: 'verbos',
      count: 2,
    );
    expect(qs.length, 2);
    final prompts = qs.map((q) => q.prompt).toSet();
    expect(prompts.length, 2); // sin repetir
  });

  test('direction fromKey resuelve la dirección persistida', () {
    expect(TranslationDirection.fromKey('es-en'), TranslationDirection.esToEn);
    expect(TranslationDirection.fromKey('en-es'), TranslationDirection.enToEs);
    expect(TranslationDirection.fromKey(null), TranslationDirection.esToEn);
  });

  test('categoryLabel etiqueta conocidas y capitaliza las futuras', () {
    expect(TranslationDictionary.categoryLabel('verbos'), 'Verbos');
    expect(TranslationDictionary.categoryLabel('adverbios'), 'Adverbios');
    expect(TranslationDictionary.categoryLabel(''), 'Todas');
  });

  test('los diccionarios reales es-en.json y en-es.json parsean', () async {
    final dict = TranslationDictionary(
      loader: (d) => File('assets/dictionary/${d.assetFile}').readAsString(),
    );

    final esEn = await dict.load(TranslationDirection.esToEn);
    expect(esEn, isNotEmpty);
    final names = esEn.map((c) => c.name).toList();
    expect(names, containsAll(['verbos', 'sustantivos', 'adjetivos']));

    final enEs = await dict.load(TranslationDirection.enToEs);
    expect(enEs, isNotEmpty);
    expect(
      enEs.map((c) => c.name).toList(),
      containsAll(['verbos', 'sustantivos', 'adjetivos']),
    );

    // Sanity: una pregunta real se puede generar en ambas direcciones.
    final q = await dict.randomQuestion(TranslationDirection.esToEn);
    expect(q, isNotNull);
    expect(q!.prompt, isNotEmpty);
    expect(q.answers, isNotEmpty);
  });
}
