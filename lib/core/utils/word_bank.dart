import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

/// Reservorio de palabras para los modos de juego.
///
/// Carga el diccionario desde `assets/dictionary/spanish.json` (declarado en
/// `pubspec.yaml`) de forma perezosa y cacheada. Elegir un subconjunto es
/// una operación trivial para Dart (unos pocos miles de entradas), por lo que
/// no se necesita Rust/FFI: la selección ocurre una vez por partida, no por
/// pulsación de tecla.
class WordBank {
  WordBank({
    Future<String> Function()? loader,
    Random? random,
  })  : _loader = loader ?? _defaultLoader,
        _random = random ?? Random();

  /// Ruta del asset del banco de palabras. Vive en `assets/dictionary/` y está
  /// declarada en `pubspec.yaml`: apuntar a `lib/` no empaqueta nada y
  /// `loadString` lanza en tiempo de ejecución.
  static const kAssetPath = 'assets/dictionary/spanish.json';

  static Future<String> _defaultLoader() => rootBundle.loadString(kAssetPath);

  final Future<String> Function() _loader;
  final Random _random;

  Future<List<String>>? _all;

  Future<List<String>> get _loadAll async =>
      _all ??= _loadAndParse();

  Future<List<String>> _loadAndParse() async {
    final json = await _loader();
    final raw = jsonDecode(json) as List<dynamic>;
    return raw
        .map((e) => e as String)
        .map(_normalize)
        .where((w) => w.isNotEmpty)
        .toList();
  }

  /// Devuelve [count] palabras aleatorias y sin repetir.
  Future<List<String>> randomWords(int count) async {
    final words = await _loadAll;
    final copy = [...words]..shuffle(_random);
    if (copy.length <= count) return copy;
    return copy.take(count).toList();
  }

  /// Devuelve una frase aleatoria (palabras sin repetir) para el modo Duelo.
  Future<String> randomSentence({int words = 9}) async {
    final pool = await randomWords(words);
    return pool.join(' ');
  }

  /// Normaliza una palabra: recorta, baja a minúsculas y compone los acentos
  /// (convierte secuencias base + caracter combinante en una letra única).
  ///
  /// El diccionario empaquetado (`spanish.json`) contiene tildes como
  /// caracteres combinantes Unicode (p. ej. `a` + U+0301 en vez de `á`).
  /// Sin esta normalización, el acento se renderizaría como carácter suelto
  /// (la "tilde donde no es") y el matching de tipeo no coincidiría con la
  /// letra precompuesta que el jugador teclea.
  String _normalize(String w) {
    final lower = w.trim().toLowerCase();
    final sb = StringBuffer();
    var i = 0;
    while (i < lower.length) {
      final ch = lower[i];
      if (i + 1 < lower.length) {
        final next = lower[i + 1];
        final composed = _compose(ch, next);
        if (composed != null) {
          sb.write(composed);
          i += 2;
          continue;
        }
      }
      sb.write(ch);
      i++;
    }
    return sb.toString();
  }

  /// Combina una letra base con un caracter de acento combinante en la letra
  /// precompuesta correspondiente (NFC para los acentos del español).
  /// Devuelve `null` si no hay combinación válida.
  static String? _compose(String base, String mark) {
    final m = mark.codeUnitAt(0);
    switch (base) {
      case 'a':
        if (m == 0x301) return 'á';
      case 'e':
        if (m == 0x301) return 'é';
      case 'i':
        if (m == 0x301) return 'í';
      case 'o':
        if (m == 0x301) return 'ó';
      case 'u':
        if (m == 0x301) return 'ú';
      case 'n':
        if (m == 0x303) return 'ñ';
    }
    return null;
  }
}