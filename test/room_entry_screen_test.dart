import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/presentation/screens/room_entry_screen.dart';

import 'helpers/l10n_test_utils.dart';

/// Envuelve el app en un ProviderScope (necesario porque RoomEntryScreen es
/// un ConsumerStatefulWidget que lee roomControllerProvider).
Widget _app(GoRouter router) => ProviderScope(
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: kTestLocalizationsDelegates(),
        supportedLocales: kTestSupportedLocales,
        locale: kTestLocale,
      ),
    );

void main() {
  testWidgets('muestra el botón "Practicar (un jugador)" y navega a '
      '/practice/config con el modo elegido', (tester) async {
    Object? lastExtra;
    bool navigated = false;

    final router = GoRouter(
      initialLocation: '/room-entry',
      routes: [
        GoRoute(
          path: '/room-entry',
          builder: (context, state) =>
              RoomEntryScreen(mode: state.extra as GameMode?),
        ),
        GoRoute(
          path: '/practice/config',
          builder: (context, state) {
            navigated = true;
            lastExtra = state.extra;
            return const Scaffold(body: SizedBox());
          },
        ),
      ],
    );

    await tester.pumpWidget(
      _app(router),
    );
    await tester.pumpAndSettle();

    // NeoButton renderiza el label en MAYÚSCULAS.
    expect(find.text('PRACTICAR (UN JUGADOR)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('PRACTICAR (UN JUGADOR)'),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('PRACTICAR (UN JUGADOR)'));
    await tester.pumpAndSettle();

    expect(navigated, isTrue);
    expect(lastExtra, GameMode.sprint);
  });

  testWidgets('en modo duelo envía GameMode.duel al pulsar practicar',
      (tester) async {
    Object? lastExtra;
    final router = GoRouter(
      initialLocation: '/room-entry',
      routes: [
        GoRoute(
          path: '/room-entry',
          builder: (context, state) =>
              RoomEntryScreen(mode: state.extra as GameMode?),
        ),
        GoRoute(
          path: '/practice/config',
          builder: (context, state) {
            lastExtra = state.extra;
            return const Scaffold(body: SizedBox());
          },
        ),
      ],
    );

    await tester.pumpWidget(
      _app(router),
    );
    await tester.pumpAndSettle();

    // Navegamos a la room-entry con el modo duelo.
    router.go('/room-entry', extra: GameMode.duel);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('PRACTICAR (UN JUGADOR)'),
      100,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('PRACTICAR (UN JUGADOR)'));
    await tester.pumpAndSettle();

    expect(lastExtra, GameMode.duel);
  });

  testWidgets('muestra botón de ayuda y abre dialog de sprint',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/room-entry',
      routes: [
        GoRoute(
          path: '/room-entry',
          builder: (context, state) =>
              RoomEntryScreen(mode: state.extra as GameMode?),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.question_mark_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.question_mark_rounded));
    await tester.pumpAndSettle();

    expect(find.text('OBJETIVO'), findsOneWidget);
    expect(find.textContaining('SPRINT'), findsWidgets);

    await tester.tap(find.text('CERRAR'));
    await tester.pumpAndSettle();

    expect(find.text('OBJETIVO'), findsNothing);
  });

  testWidgets('muestra reglas de duelo', (tester) async {
    final router = GoRouter(
      initialLocation: '/room-entry',
      routes: [
        GoRoute(
          path: '/room-entry',
          builder: (context, state) =>
              RoomEntryScreen(mode: state.extra as GameMode?),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    router.go('/room-entry', extra: GameMode.duel);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.question_mark_rounded));
    await tester.pumpAndSettle();

    expect(find.textContaining('Traduce'), findsOneWidget);
    expect(find.textContaining('DUELO'), findsWidgets);

    await tester.tap(find.text('CERRAR'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Traduce'), findsNothing);
  });

  testWidgets('muestra reglas de basta', (tester) async {
    final router = GoRouter(
      initialLocation: '/room-entry',
      routes: [
        GoRoute(
          path: '/room-entry',
          builder: (context, state) =>
              RoomEntryScreen(mode: state.extra as GameMode?),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    router.go('/room-entry', extra: GameMode.basta);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.question_mark_rounded));
    await tester.pumpAndSettle();

    expect(find.textContaining('PARAR'), findsWidgets);
    expect(find.textContaining('BASTA'), findsWidgets);

    await tester.tap(find.text('CERRAR'));
    await tester.pumpAndSettle();

    expect(find.textContaining('PARAR'), findsNothing);
  });
}
