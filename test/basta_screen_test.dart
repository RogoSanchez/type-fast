import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/basta/application/basta_controller.dart';
import 'package:type_fast/features/basta/presentation/screens/basta_game_screen.dart';
import 'package:type_fast/features/basta/presentation/screens/basta_screen.dart';
import 'package:type_fast/features/basta/presentation/screens/letter_roulette_screen.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';

import 'helpers/fakes.dart';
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
      // La ruleta se auto-tira al entrar y el host publica la semilla contra
      // la hora de servidor: sin este fake el test llegaría a Firebase.
      matchRepositoryProvider.overrideWithValue(FakeMatchRepository()),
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

  /// Fase `letter` sin semilla todavía: la ruleta aún no aterrizó.
  BastaState letterState({required bool isHost}) => BastaState(
        phase: BastaPhase.letter,
        letter: '',
        categories: const ['Animal', 'Ciudad', 'Comida'],
        timeLeft: 60,
        duration: 60,
        isHost: isHost,
      );

  // La ruleta ya no tiene botón "Girar": se tira sola al entrar. En online la
  // lanza el host y el resto reproduce su semilla, así que el no-host se queda
  // esperando sin revelar nada.
  //
  // El giro del host no se cubre aquí: arranca el protocolo de red (publicar
  // semilla, esperar el instante compartido y arrancar el ticker de la ronda),
  // que es lógica de `BastaSpinController`, no de esta pantalla.
  testWidgets('LetterRouletteScreen (no-host) espera sin revelar la letra',
      (tester) async {
    await tester.pumpWidget(
      _wrap(const LetterRouletteScreen(), state: letterState(isHost: false)),
    );
    // La ruleta anima: NO usar pumpAndSettle (no se asienta); avanzar frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('LETRA DE LA RONDA'), findsOneWidget);
    // Marcador neutro: sin semilla no se muestra ninguna letra concreta.
    expect(find.text('?'), findsOneWidget);
    // El botón manual ya no existe.
    expect(find.text('GIRAR'), findsNothing);
  });

  testWidgets('LetterRouletteScreen muestra la letra ya fijada de la ronda',
      (tester) async {
    const landed = BastaState(
      phase: BastaPhase.letter,
      letter: 'M',
      categories: ['Animal', 'Ciudad', 'Comida'],
      timeLeft: 60,
      duration: 60,
      isHost: false,
    );
    await tester.pumpWidget(_wrap(const LetterRouletteScreen(), state: landed));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('M'), findsOneWidget);
    expect(find.text('?'), findsNothing);
  });
}