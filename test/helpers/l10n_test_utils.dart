import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:type_fast/l10n/app_localizations.dart';

/// Delegados de localización para widget-tests.
///
/// Incluye los delegados de `AppLocalizations` y los globales de Material,
/// imitando la configuración de `main.dart`.
List<LocalizationsDelegate<dynamic>> kTestLocalizationsDelegates() => [
      ...AppLocalizations.localizationsDelegates,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];

/// Idiomas soportados en tests (en/es/sr).
const List<Locale> kTestSupportedLocales = [
  Locale('en'),
  Locale('es'),
  Locale('sr'),
];

/// Locale forzado en tests para que los textos asertados en español
/// (p. ej. "PALABRAS", "TIEMPO DE PARTIDA") coincidan con las traducciones.
const Locale kTestLocale = Locale('es');