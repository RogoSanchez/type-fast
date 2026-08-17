import 'package:hive_flutter/hive_flutter.dart';

/// Persistencia del idioma elegido por el usuario en Hive (caja `userPrefs`).
///
/// Guarda solo el código (`en` / `es`). Devuelve `null` si el usuario nunca ha
/// elegido idioma, lo que permite a `main.dart` resolver al idioma del
/// dispositivo en el primer arranque.
class LocaleRepository {
  LocaleRepository({Box? box}) : _box = box ?? Hive.box('userPrefs');

  final Box _box;

  static const _localeKey = 'localeCode';

  /// Código de idioma guardado (`en`/`es`) o `null` si no hay preferencia.
  String? load() => _box.get(_localeKey) as String?;

  Future<void> save(String code) => _box.put(_localeKey, code);
}