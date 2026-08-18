import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/basta/application/basta_controller.dart';
import 'package:type_fast/features/basta/presentation/screens/basta_game_screen.dart';
import 'package:type_fast/features/basta/presentation/screens/basta_screen.dart';
import 'package:type_fast/features/basta/presentation/screens/letter_roulette_screen.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';

import 'helpers/l10n_test_utils.dart';

/// Controlador fake: mantiene el estado inyectado (p. ej. `playing`) porque
/// `reset`/`start` no re-inicializan a `letter` durante el arranque de la
/// pantalla. El resto de métodos reales (submitAnswer…) son seguros en test.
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

/// Estado de juego típico: fase `playing`, letra 'M', 3 categorías.
const _playingState = BastaState(
  phase: BastaPhase.playing,
  letter: 'M',
  categories: ['Animal', 'Ciudad', 'Comida'],
  timeLeft: 42,
  duration: 60,
  isHost: true,
);

Widget _wrap(Widget child, {BastaState? state}) {
  return ProviderScope(
    overrides: [
      bastaControllerProvider.overrideWith(
        (ref) => _FakeBastaController(ref, state ?? _playingState),
      ),
    ],
    child: MaterialApp(
      home: child,
      localizationsDelegates: kTestLocalizationsDelegates(),
      supportedLocales: kTestSupportedLocales,
      locale: kTestLocale,
    ),
  );
}

void main() {
  testWidgets('BastaScreen (práctica) en fase playing muestra las categorías '
      'y el botón Parar', (tester) async {
    await tester.pumpWidget(_wrap(const BastaScreen(practice: true)));
    await tester.pumpAndSettle();

    // Necesario para que el contenedor no dependa de ninguna fuente de red.
    expect(find.byType(BastaGameScreen), findsOneWidget);
    expect(find.text('ANIMAL'), findsOneWidget);
    expect(find.text('CIUDAD'), findsOneWidget);
    expect(find.text('COMIDA'), findsOneWidget);
    expect(find.text('PARAR'), findsOneWidget);
    // Timer y letra de la cabecera.
    expect(find.text('M'), findsOneWidget);
    expect(find.text('42s'), findsOneWidget);
  });

  testWidgets('BastaGameScreen muestra una fila de entrada por categoría',
      (tester) async {
    // El contenedor real aporta el Scaffold; aquí se simula para tener el
    // ancestro Material que exige el TextField.
    await tester.pumpWidget(
      _wrap(const Scaffold(body: BastaGameScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('PARAR'), findsOneWidget);
  });

  testWidgets('LetterRouletteScreen muestra Girar para el host',
      (tester) async {
    // Fase `letter` con host: el botón Girar habilita la ruleta.
    const hostLetterState = BastaState(
      phase: BastaPhase.letter,
      letter: '',
      categories: ['Animal', 'Ciudad', 'Comida'],
      timeLeft: 60,
      duration: 60,
      isHost: true,
    );
    await tester.pumpWidget(
      _wrap(const LetterRouletteScreen(), state: hostLetterState),
    );
    await tester.pumpAndSettle();

    // NeoButton renderiza el label en MAYÚSCULAS.
    expect(find.text('GIRAR'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
  });

  testWidgets('LetterRouletteScreen espera la tirada para el no-host',
      (tester) async {
    const guestLetterState = BastaState(
      phase: BastaPhase.letter,
      letter: '',
      categories: ['Animal', 'Ciudad', 'Comida'],
      timeLeft: 60,
      duration: 60,
      isHost: false,
    );
    await tester.pumpWidget(
      _wrap(const LetterRouletteScreen(), state: guestLetterState),
    );
    // El aviso de espera incluye un spinner indeterminado: NO usar
    // pumpAndSettle (nunca se asienta); avanzar frames explícitos.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Sin host: en lugar de Girar se muestra el aviso de espera.
    expect(find.text('GIRAR'), findsNothing);
    expect(find.text('Esperando tirada…'), findsOneWidget);
  });
}