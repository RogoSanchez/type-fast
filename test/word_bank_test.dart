import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/utils/word_bank.dart';

void main() {
  WordBank bankWith(String json) =>
      WordBank(loader: () async => json);

  test('randomWords devuelve count palabras distintas y sin repetir', () async {
    final bank = bankWith('["hola","mundo","tecla","veloz","isla","luna"]');
    final words = await bank.randomWords(4);
    expect(words.length, 4);
    expect(words.toSet().length, 4);
  });

  test('randomWords devuelve todas si hay menos de count', () async {
    final bank = bankWith('["a","b"]');
    final words = await bank.randomWords(10);
    expect(words.length, 2);
  });

  test('normaliza a minúsculas y recorta espacios', () async {
    final bank = bankWith('["  Hola  ","Mundo"]');
    final words = await bank.randomWords(2);
    expect(words.contains('hola'), isTrue);
    expect(words.contains('mundo'), isTrue);
  });

  test('compone tildes combinantes en letras precompuestas', () async {
    // 'a\u0301' = a + U+0301 (combinante), debe salir 'á'.
    final bank = bankWith(
      '["a\\u0301baco","accio\\u0301n","an\\u0303o","exito"]',
    );
    final words = await bank.randomWords(10);
    expect(words.contains('ábaco'), isTrue, reason: 'debe componer a+aguda');
    expect(words.contains('acción'), isTrue, reason: 'debe componer o+aguda');
    expect(words.contains('año'), isTrue, reason: 'debe componer n+tilde');
    expect(words.contains('exito'), isTrue);
    // Ninguna palabra debe conservar el caracter combinante suelto.
    for (final w in words) {
      expect(w.contains('\u0301'), isFalse, reason: 'sin aguda combinante');
      expect(w.contains('\u0303'), isFalse, reason: 'sin tilde combinante');
    }
  });

  test('ignora entradas vacías', () async {
    final bank = bankWith('["", "hola", "   "]');
    final words = await bank.randomWords(10);
    expect(words, ['hola']);
  });

  test('randomSentence une palabras con espacios sin repetir', () async {
    final bank = bankWith('["a","b","c"]');
    final sentence = await bank.randomSentence(words: 3);
    final parts = sentence.split(' ');
    expect(parts.length, 3);
    expect(parts.toSet(), {'a', 'b', 'c'});
  });

  test('carga y cachea el JSON una sola vez', () async {
    var loads = 0;
    final bank = WordBank(
      loader: () async {
        loads++;
        return '["hola","mundo"]';
      },
    );
    await bank.randomWords(1);
    await bank.randomWords(1);
    await bank.randomSentence();
    expect(loads, 1);
  });
}