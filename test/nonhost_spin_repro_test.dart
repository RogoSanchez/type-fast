import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/basta/application/basta_controller.dart';
import 'package:type_fast/features/basta/application/letter_roulette.dart';
import 'package:type_fast/features/basta/presentation/screens/letter_roulette_screen.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';

import 'helpers/fakes.dart';
import 'helpers/l10n_test_utils.dart';

class _FakeBastaController extends BastaController {
  _FakeBastaController(super.ref, this.initial) {
    state = initial;
  }

  final BastaState initial;

  @override
  void reset() {}

  @override
  void start(BastaMatch match, {required bool isHost}) {}
}

void main() {
  testWidgets('non-host gira la ruleta cuando llega seed+startAt',
      (tester) async {
    const seed = 7;
    // Reloj de servidor fijo: el delay de arranque es EXACTO (2000 ms) y el
    // test no depende del tiempo real de ejecución.
    const base = 10_000_000;
    final repo = FixedClockMatchRepository(serverTime: base);
    final startAt = base + kRouletteSpinDelay.inMilliseconds;

    final guestState = BastaState(
      phase: BastaPhase.letter,
      letter: '',
      letterSeed: seed,
      spinStartAt: startAt,
      categories: const ['Animal', 'Ciudad', 'Comida'],
      timeLeft: 60,
      duration: 60,
      isHost: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bastaControllerProvider.overrideWith(
            (ref) => _FakeBastaController(ref, guestState),
          ),
          matchRepositoryProvider.overrideWithValue(repo),
          tickPlayerProvider.overrideWithValue(FakeTickPlayer()),
        ],
        child: MaterialApp(
          home: const LetterRouletteScreen(),
          localizationsDelegates: kTestLocalizationsDelegates(),
          supportedLocales: kTestSupportedLocales,
          locale: kTestLocale,
        ),
      ),
    );
    // La rueda arranca de inmediato (delay de servidor = 0): al avanzar hasta
    // la mitad del giro el hub muestra una letra real bajo la flecha (ya no el
    // marcador neutro '?').
    await tester.pump();
    await tester.pump(kRouletteSpinDuration ~/ 2);
    expect(find.text('?'), findsNothing);

    // Completar la animación: la rueda aterriza y el hub muestra la letra
    // determinista de la semilla (función de seed compartido).
    await tester.pump(kRouletteSpinDuration ~/ 2);
    expect(find.text(letterFromSeed(seed)), findsOneWidget);

    // No hay botón GIRAR para el no-host.
    expect(find.text('GIRAR'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}