import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/matchmaking/application/practice_config.dart';
import 'package:type_fast/features/matchmaking/presentation/screens/practice_result_screen.dart';
import 'package:type_fast/features/sprint/application/sprint_controller.dart';

import 'helpers/fakes.dart';
import 'helpers/l10n_test_utils.dart';

class _SeededSprintController extends SprintController {
  _SeededSprintController(super.ref, this.seeded) {
    state = seeded;
  }

  final SprintState seeded;
}

void main() {
  testWidgets('sprint: muestra PALABRAS/WPM/PRECISIÓN y NO escribe historial '
      'ni repo', (tester) async {
    final history = FakeHistoryRepository();
    final matchRepo = FakeMatchRepository();

    final container = ProviderContainer(
      overrides: [
        historyRepositoryProvider.overrideWithValue(history),
        matchRepositoryProvider.overrideWithValue(matchRepo),
        roomRepositoryProvider.overrideWithValue(FakeRoomRepository()),
        // El intersticial que se dispara al ver el resultado lee las prefs
        // locales; sin este fake se buscaría la caja real de Hive.
        userPrefsRepositoryProvider.overrideWithValue(FakeUserPrefsRepository()),
        sprintControllerProvider.overrideWith(
          (ref) => _SeededSprintController(
            ref,
            const SprintState(
              phase: SprintPhase.finished,
              finished: true,
              currentWordIndex: 12,
              wpm: 42.5,
              accuracy: 0.94,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/practice-result',
      routes: [
        GoRoute(
          path: '/practice-result',
          builder: (context, state) =>
              PracticeResultScreen(args: state.extra as PracticeRouteArgs?),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: SizedBox()),
        ),
        GoRoute(
          path: '/practice',
          builder: (context, state) => const Scaffold(body: SizedBox()),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PALABRAS'), findsOneWidget);
    expect(find.text('WPM'), findsOneWidget);
    expect(find.text('PRECISIÓN'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('42.5'), findsOneWidget);

    // 🔴 La práctica no escribe en el historial ni en Firebase.
    expect(history.addCalls, 0);
    expect(matchRepo.updateCalls, isEmpty);
    expect(matchRepo.winnerResolutions, isEmpty);
    expect(matchRepo.finishMatchCalls, isEmpty);

    // "Jugar de nuevo" vuelve a la pantalla de práctica con el mismo extra.
    await tester.tap(find.text('JUGAR DE NUEVO'));
    await tester.pumpAndSettle();
  });
}
