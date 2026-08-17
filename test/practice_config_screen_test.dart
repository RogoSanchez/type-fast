import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/features/matchmaking/application/practice_config.dart';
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

  testWidgets('"Comenzar práctica" navega a /practice con el modo + config',
      (tester) async {
    Object? lastExtra;
    final router = GoRouter(
      initialLocation: '/practice/config',
      routes: [
        GoRoute(
          path: '/practice/config',
          builder: (context, state) =>
              PracticeConfigScreen(mode: state.extra as GameMode?),
        ),
        GoRoute(
          path: '/practice',
          builder: (context, state) {
            lastExtra = state.extra;
            return const Scaffold(body: SizedBox());
          },
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('COMENZAR PRÁCTICA'));
    await tester.tap(find.text('COMENZAR PRÁCTICA'));
    await tester.pumpAndSettle();

    expect(lastExtra, isA<PracticeRouteArgs>());
    final args = lastExtra as PracticeRouteArgs;
    expect(args.mode, GameMode.sprint); // default sin extra
    expect(args.config.timerSeconds, 60); // sprint por defecto -> 60s
  });
}
