import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/basta/application/basta_defaults.dart';
import 'package:type_fast/l10n/app_localizations.dart';

void main() {
  test('defaultBastaCategories devuelve las categorías en español (es)',
      () {
    final l10n = lookupAppLocalizations(const Locale('es'));
    expect(
      defaultBastaCategories(l10n),
      ['Animal', 'País o ciudad', 'Comida', 'Nombre'],
    );
  });

  test('defaultBastaCategories devuelve las categorías en inglés (en)', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      defaultBastaCategories(l10n),
      ['Animal', 'City or country', 'Food', 'Name'],
    );
  });

  test('las categorías por defecto difieren por idioma (es vs en)', () {
    final es = defaultBastaCategories(lookupAppLocalizations(const Locale('es')));
    final en = defaultBastaCategories(lookupAppLocalizations(const Locale('en')));
    expect(es, isNot(equals(en)));
    expect(es.length, en.length); // misma cantidad, distinta traducción
  });
}