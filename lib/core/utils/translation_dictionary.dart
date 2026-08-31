import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

/// Dirección de traducción del modo Duelo ↔ Traducción.
///
/// Cada dirección apunta a su propio diccionario empaquetado (`es-en.json` o
/// `en-es.json`). Añadir una dirección nueva a futuro = añadir un caso al enum
/// (con su `assetFile` y etiquetas de UI) y su JSON correspondiente: el resto
/// del juego no necesita cambios.
enum TranslationDirection {
  esToEn('es-en.json', 'ES → EN'),
  enToEs('en-es.json', 'EN → ES');

  const TranslationDirection(this.assetFile, this.label);

  final String assetFile;
  final String label;

  /// Clave estable para persistir en Firebase (sin extensión).
  String get key => assetFile.replaceAll('.json', '');

  /// Resuelve la dirección desde su clave persistida; por defecto [esToEn].
  static TranslationDirection fromKey(String? key) =>
      key == 'en-es' ? TranslationDirection.enToEs : TranslationDirection.esToEn;

  /// Idioma en el que se muestra la palabra.
  String get sourceLang => this == esToEn ? 'Español' : 'Inglés';

  /// Idioma en el que el jugador debe escribir.
  String get targetLang => this == esToEn ? 'Inglés' : 'Español';

  /// Instrucción human-readable para la UI.
  String get instruction =>
      this == esToEn ? 'TRADUCE AL INGLÉS' : 'TRADUCE AL ESPAÑOL';
}

/// Una pregunta de traducción: palabra a mostrar + lista de respuestas válidas.
///
/// El valor del diccionario puede ser un string, una cadena con comas
/// (`"smart, clever"`) o un array JSON (`["smart","clever"]`): el parseo
/// siempre lo normaliza a [answers] como `List<String>`, permitiendo aceptar
/// más de una traducción por palabra. Cada pregunta pertenece a una
/// [category] (p. ej. `verbos`, `sustantivos`, `adjetivos` o futuras).
class TranslationQuestion {
  const TranslationQuestion({
    required this.prompt,
    required this.answers,
    required this.category,
  });

  final String prompt;
  final List<String> answers;
  final String category;

  /// `true` si la pregunta admite más de una traducción válida.
  bool get isMultiAnswer => answers.length > 1;

  /// Comprueba si [input], normalizada, está dentro de las respuestas válidas.
  bool accepts(String input) {
    final normalized = TranslationDictionary.normalize(input);
    if (normalized.isEmpty) return false;
    return answers.any(
      (a) => TranslationDictionary.normalize(a) == normalized,
    );
  }
}

/// Una categoría del diccionario (clave top-level: `verbos`, `sustantivos`...).
///
/// Las categorías se cargan de forma dinámica a partir de las claves del JSON,
/// por lo que añadir una categoría nueva NO exige cambios de código.
class TranslationCategory {
  const TranslationCategory({required this.name, required this.questions});

  final String name;
  final List<TranslationQuestion> questions;
}

/// Reservorio de traducciones para el modo Duelo de Traducción.
///
/// Carga el diccionario de la dirección indicada (asset empaquetado) de forma
/// perezosa y cacheada por dirección. Proporciona:
///  - categorías dinámicas ([categoryNames]) para los selectores de la UI;
///  - una pregunta aleatoria ([randomQuestion]) con filtro opcional de
///    categoría, para generar las rondas de la partida.
///
/// La decisión de montar cada ronda ocurre una vez por partida (no por
/// pulsación de tecla), igual que el `WordBank` de los modos de tipeo.
class TranslationDictionary {
  TranslationDictionary({
    Future<String> Function(TranslationDirection direction)? loader,
    Random? random,
  })  : _loader = loader ?? _defaultLoader,
        _random = random ?? Random();

  /// Carpeta de los diccionarios, declarada en `pubspec.yaml`. Apuntar a
  /// `lib/` no empaqueta nada y `loadString` lanza en tiempo de ejecución.
  static const kAssetDir = 'assets/dictionary';

  static Future<String> _defaultLoader(TranslationDirection d) =>
      rootBundle.loadString('$kAssetDir/${d.assetFile}');

  final Future<String> Function(TranslationDirection direction) _loader;
  final Random _random;

  /// Cache por dirección: evita releer/re-parsecar el JSON en cada pregunta,
  /// modificando el diccionario sobre la marcha al crecer el archivo.
  final Map<TranslationDirection, Future<List<TranslationCategory>>> _cache = {};

  /// Carga (y cachea) todas las categorías del diccionario de [direction].
  Future<List<TranslationCategory>> load(TranslationDirection direction) =>
      _cache.putIfAbsent(direction, () => _load(direction));

  Future<List<TranslationCategory>> _load(TranslationDirection direction) async {
    final raw = jsonDecode(await _loader(direction)) as Map<String, dynamic>;
    final categories = <TranslationCategory>[];
    raw.forEach((categoryName, value) {
      final map = value as Map<String, dynamic>;
      final questions = <TranslationQuestion>[];
      map.forEach((prompt, answer) {
        final answers = _parseAnswers(answer);
        if (answers.isNotEmpty) {
          questions.add(
            TranslationQuestion(
              prompt: prompt,
              answers: answers,
              category: categoryName,
            ),
          );
        }
      });
      if (questions.isNotEmpty) {
        categories.add(
          TranslationCategory(name: categoryName, questions: questions),
        );
      }
    });
    return categories;
  }

  /// Nombres de categoría disponibles en el diccionario de [direction].
  Future<List<String>> categoryNames(TranslationDirection direction) async =>
      (await load(direction)).map((c) => c.name).toList();

  /// Devuelve una pregunta aleatoria de la categoría indicada (o de cualquier
  /// categoría si [category] es null). `null` si no hay preguntas disponibles.
  Future<TranslationQuestion?> randomQuestion(
    TranslationDirection direction, {
    String? category,
  }) async {
    final categories = await load(direction);
    if (categories.isEmpty) return null;

    TranslationCategory? pool;
    if (category != null) {
      for (final c in categories) {
        if (c.name == category) {
          pool = c;
          break;
        }
      }
    } else {
      pool = categories[_random.nextInt(categories.length)];
    }

    if (pool == null || pool.questions.isEmpty) return null;
    return pool.questions[_random.nextInt(pool.questions.length)];
  }

  /// Genera [count] preguntas aleatorias y sin repetir para una partida,
  /// respetando el filtro de [category] si se indica.
  Future<List<TranslationQuestion>> randomQuestions(
    TranslationDirection direction, {
    String? category,
    int count = 12,
  }) async {
    final categories = await load(direction);
    List<TranslationQuestion> pool;
    if (category != null) {
      TranslationCategory? cat;
      for (final c in categories) {
        if (c.name == category) {
          cat = c;
          break;
        }
      }
      pool = cat?.questions ?? const [];
    } else {
      pool = [for (final c in categories) ...c.questions];
    }

    if (pool.length <= count) return List.of(pool)..shuffle(_random);
    final copy = List.of(pool)
      ..shuffle(_random);
    return copy.take(count).toList();
  }

  /// Etiqueta presentable de una categoría (las desconocidas se capitalizan).
  static String categoryLabel(String name) {
    final known = {
      'verbos': 'Verbos',
      'sustantivos': 'Sustantivos',
      'adjetivos': 'Adjetivos',
    };
    final mapped = known[name];
    if (mapped != null) return mapped;
    if (name.isEmpty) return 'Todas';
    return name[0].toUpperCase() + name.substring(1);
  }

  /// Normaliza el valor de una respuesta del diccionario a una lista de
  /// respuestas. Soporta:
  ///  - String simple: `"run"` -> `["run"]`
  ///  - Cadena con comas: `"smart, clever"` -> `["smart", "clever"]`
  ///  - Array JSON: `["run","jog"]` -> tal cual
  static List<String> _parseAnswers(dynamic value) {
    if (value is List) {
      return value
          .map((e) => normalize(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (value is String) {
      return value
          .split(',')
          .map((e) => normalize(e))
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const <String>[];
  }

  /// Normaliza una palabra para comparar con seguridad en [TranslationQuestion.accepts]:
  /// recorta, baja a minúsculas, compone los acentos (NFC), elimina la puntuación
  /// y colapsa los espacios múltiples.
  static String normalize(String input) {
    final composed = _compose(input.trim().toLowerCase());
    // Conserva letras, números, espacios y apóstrofes simples (nombres como
    // "África" o "today's"): descarta signos y tildes separadas de más.
    final buffer = StringBuffer();
    var lastWasSpace = true;
    for (int i = 0; i < composed.length; i++) {
      final ch = composed[i];
      if (ch == ' ' || ch == '\t') {
        if (!lastWasSpace) {
          buffer.write(' ');
          lastWasSpace = true;
        }
        continue;
      }
      if (_isAlphaNumeric(ch) || ch == "'") {
        buffer.write(ch);
        lastWasSpace = false;
      }
    }
    return buffer.toString().trim();
  }

  static bool _isAlphaNumeric(String ch) {
    final c = ch.codeUnitAt(0);
    // Letras/Acentos y dígitos básicos (p. ej. "ñ", "á", "0").
    if ((c >= 0x30 && c <= 0x39)) return true; // 0-9
    if ((c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A)) return true;
    // Rango general de letras latinas (urst) e hispánicas acentuadas (á é í ó
    // ú ü ñ). Número de char fuera del rango sencillo.
    if (c < 0xC0 || c > 0x24F) return false;
    return true;
  }

  /// Compone secuencias base + acento combinante (NFC) para que "e" + U+0301
  /// se compare igual que "é". Los diccionarios actuales ya usan letras
  /// precompuestas, pero este paso protege ante datos futuros con acentos
  /// combinantes (como las del `spanish.json` original).
  static String _compose(String s) {
    final sb = StringBuffer();
    var i = 0;
    while (i < s.length) {
      final base = s[i];
      if (i + 1 < s.length) {
        final mark = s[i + 1];
        final composed = _composePair(base, mark);
        if (composed != null) {
          sb.write(composed);
          i += 2;
          continue;
        }
      }
      sb.write(base);
      i++;
    }
    return sb.toString();
  }

  /// Combina una letra base con un acento combinante en la letra precompuesta.
  static String? _composePair(String base, String mark) {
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
        if (m == 0x308) return 'ü';
      case 'n':
        if (m == 0x303) return 'ñ';
    }
    return null;
  }
}