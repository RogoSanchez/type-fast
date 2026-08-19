import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/basta/application/basta_controller.dart';
import 'package:type_fast/features/basta/application/letter_roulette.dart';
import 'package:type_fast/features/basta/presentation/screens/letter_roulette_screen.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';

import 'helpers/fakes.dart';
import 'helpers/l10n_test_utils.dart';

/// Reloj de servidor fijo compartido con el repo (determinismo del delay).
const int kBaseServerTime = 10_000_000;

BastaMatch _seedMatch({int seed = 7}) {
  return Match.basta(
    matchId: 'match-x',
    mode: GameMode.basta,
    status: 'playing',
    durationSeconds: 60,
    players: const {
      'u1': PlayerState(displayName: 'Ana'),
    },
    categories: const ['animales', 'cosas', 'nombres'],
    totalRounds: 5,
    currentRound: 1,
    roundPhase: 'letter',
    letter: '',
    letterSeed: seed,
    spinStartAt: kBaseServerTime + kRouletteSpinDelay.inMilliseconds,
  ) as BastaMatch;
}

void main() {
  testWidgets('e2e no-host: la semilla llega via watch -> la rueda gira',
      (tester) async {
    final match = _seedMatch();
    late BastaController controller;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => Stream.value(null)),
          matchRepositoryProvider.overrideWithValue(
            FixedClockMatchRepository(serverTime: kBaseServerTime),
          ),
          tickPlayerProvider.overrideWithValue(FakeTickPlayer()),
          bastaControllerProvider.overrideWith((ref) {
            controller = BastaController(ref);
            return controller;
          }),
        ],
        child: MaterialApp(
          home: const LetterRouletteScreen(),
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );

    // Arranque: no-host en fase letter, sin semilla aún.
    controller.watchMatch(match.copyWith(letterSeed: 0, spinStartAt: 0));
    await tester.pump();
    expect(find.text('?'), findsOneWidget);
    expect(find.text('Esperando tirada…'), findsOneWidget);
    expect(find.text('GIRAR'), findsNothing);

    // La semilla + instante de arranque llegan por el stream (igual que
    // BastaScreen.ref.listen -> watchMatch). La rueda debe arrancar y girar.
    // La semilla + instante de arranque llegan por el stream (igual que
    // BastaScreen.ref.listen -> watchMatch). La rueda debe arrancar y girar.
    controller.watchMatch(match);
    await tester.pump();
    await tester.pump(kRouletteSpinDelay);
    await tester.pump(kRouletteSpinDuration ~/ 2);
    expect(find.text('?'), findsNothing);

    await tester.pump(kRouletteSpinDuration ~/ 2);
    expect(find.text(letterFromSeed(match.letterSeed)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}