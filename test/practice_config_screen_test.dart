import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/presentation/screens/practice_config_screen.dart';

import 'helpers/l10n_test_utils.dart';

void main() {
  testWidgets('sprint: muestra solo el tiempo de partida (sin dirección ni '
      'categoría)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: PracticeConfigScreen(mode: GameMode.sprint),
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TIEMPO DE PARTIDA'), findsOneWidget);
    for (final t in ['30S', '60S', '90S', '120S']) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text('DIRECCIÓN DE TRADUCCIÓN'), findsNothing);
    expect(find.text('CATEGORÍA'), findsNothing);
  });

  testWidgets('duelo: muestra tiempo, dirección y categorías', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: PracticeConfigScreen(mode: GameMode.duel),
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TIEMPO DE PARTIDA'), findsOneWidget);
    expect(find.text('DIRECCIÓN DE TRADUCCIÓN'), findsOneWidget);
    expect(find.text('ES → EN'), findsOneWidget);
    expect(find.text('EN → ES'), findsOneWidget);
    // Las categorías se cargan desde el diccionario real (asset).
    expect(find.text('CATEGORÍA'), findsOneWidget);
    expect(find.text('COMENZAR PRÁCTICA'), findsOneWidget);
  });

  testWidgets('basta: muestra tiempo por ronda y categorías (sin rondas ni '
      'visibilidad)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: PracticeConfigScreen(mode: GameMode.basta),
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TIEMPO DE PARTIDA'), findsOneWidget);
    // Editor de categorías del modo basta con las por defecto.
    expect(find.text('CATEGORÍAS'), findsOneWidget);
    expect(find.text('ANIMAL'), findsOneWidget);
    expect(find.text('COMIDA'), findsOneWidget);
    expect(find.text('COMENZAR PRÁCTICA'), findsOneWidget);
  });

  testWidgets('basta: muestra las categorías por defecto localizadas (es)',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: PracticeConfigScreen(mode: GameMode.basta),
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('COMENZAR PRÁCTICA'), findsOneWidget);
    // Categorías por defecto del basta en español.
    for (final c in ['ANIMAL', 'PAÍS O CIUDAD', 'COMIDA', 'NOMBRE']) {
      expect(find.text(c), findsOneWidget, reason: 'falta "$c"');
    }
  });
}
