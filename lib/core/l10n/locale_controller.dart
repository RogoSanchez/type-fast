import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'locale_repository.dart';

/// Idiomas soportados por la app.
const List<Locale> kAppSupportedLocales = [
  Locale('en'),
  Locale('es'),
  Locale('sr'),
];

/// Conjunto de códigos soportados (para validar inputs).
const Set<String> kAppSupportedLocaleCodes = {'en', 'es', 'sr'};

/// Repositorio accesible desde la capa de presentación/tests.
final localeRepositoryProvider = Provider<LocaleRepository>(
  (ref) => LocaleRepository(),
);

/// Controla el idioma activo de la app.
///
/// Estado: `Locale?` — es `null` cuando el usuario **nunca** ha elegido idioma,
/// de modo que `main.dart` resuelve al idioma del dispositivo. En cuanto el
/// usuario elige uno (desde Ajustes), el estado pasa a ser un `Locale` fijo y
/// se persiste en Hive.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.watch(localeRepositoryProvider).load();
    return _resolveOrNull(code);
  }

  Locale? _resolveOrNull(String? code) {
    if (code == null || !kAppSupportedLocaleCodes.contains(code)) return null;
    return Locale(code);
  }

  /// Fija y persiste el idioma. Recibe el código (`en`/`es`).
  Future<void> setLanguage(String code) async {
    if (!kAppSupportedLocaleCodes.contains(code)) return;
    state = Locale(code);
    await ref.read(localeRepositoryProvider).save(code);
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);