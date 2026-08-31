import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/features/matchmaking/application/practice_config_controller.dart';
import 'package:type_fast/features/matchmaking/application/room_config.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room.dart';
import 'package:type_fast/features/matchmaking/domain/entities/room_visibility.dart';

RoomConfigState _editor(
  GameMode mode, {
  RoomConfigTransport transport = RoomConfigTransport.online,
  String? editingRoomId,
  List<String> bastaCategories = const [],
}) =>
    RoomConfigState.initial(
      transport: transport,
      mode: mode,
      editingRoomId: editingRoomId,
      bastaCategories: bastaCategories,
    );

void main() {
  group('nearestTimerOption', () {
    test('el duelo (20 s nativos) cae al mínimo de la lista', () {
      expect(nearestTimerOption(20, kOnlineTimerOptions), 30);
    });

    test('el sprint conserva sus 60 s nativos', () {
      expect(nearestTimerOption(60, kOnlineTimerOptions), 60);
    });

    test('un valor intermedio se ajusta a la opción más cercana', () {
      expect(nearestTimerOption(100, kOnlineTimerOptions), 90);
      expect(nearestTimerOption(110, kOnlineTimerOptions), 120);
    });

    test('la LAN admite además 180 s', () {
      expect(nearestTimerOption(200, kLanTimerOptions), 180);
      expect(nearestTimerOption(200, kOnlineTimerOptions), 120);
    });
  });

  group('edición de categorías', () {
    test('añade recortando espacios', () {
      expect(withCategoryAdded(const ['Animal'], '  Comida '),
          ['Animal', 'Comida']);
    });

    test('ignora el vacío y el duplicado (devuelve la misma lista)', () {
      const current = ['Animal'];
      expect(identical(withCategoryAdded(current, '   '), current), isTrue);
      expect(identical(withCategoryAdded(current, 'Animal'), current), isTrue);
    });

    test('quita la categoría pedida', () {
      expect(withCategoryRemoved(const ['Animal', 'Comida'], 'Animal'),
          ['Comida']);
    });
  });

  group('RoomConfigState: valores iniciales', () {
    test('online arranca a 2 jugadores y con las opciones online', () {
      final s = _editor(GameMode.sprint);
      expect(s.maxPlayers, 2);
      expect(s.timerOptions, kOnlineTimerOptions);
      expect(s.timerSeconds, 60);
      expect(s.showsVisibility, isTrue);
      expect(s.loading, isFalse);
    });

    test('LAN arranca a 4 jugadores, sin visibilidad y con 180 s disponible',
        () {
      final s = _editor(GameMode.duel, transport: RoomConfigTransport.lan);
      expect(s.maxPlayers, 4);
      expect(s.timerOptions, kLanTimerOptions);
      expect(s.showsVisibility, isFalse);
      // El duelo son 20 s nativos: se ajusta al mínimo igual que online.
      expect(s.timerSeconds, 30);
    });

    test('editar una sala arranca cargando', () {
      expect(_editor(GameMode.sprint, editingRoomId: 'r1').loading, isTrue);
    });
  });

  group('RoomConfigState: ensamblado por modo', () {
    test('sprint no manda dirección, categoría, rondas ni categorías', () {
      final s = _editor(GameMode.sprint);
      expect(s.directionForMode, isNull);
      expect(s.categoryForMode, isNull);
      expect(s.roundsForMode, isNull);
      expect(s.categoriesForMode, isNull);
    });

    test('duelo manda dirección y categoría, pero no rondas ni categorías', () {
      final s = _editor(GameMode.duel).copyWith(
        direction: TranslationDirection.enToEs,
        category: 'animales',
      );
      expect(s.directionForMode, TranslationDirection.enToEs);
      expect(s.categoryForMode, 'animales');
      expect(s.roundsForMode, isNull);
      expect(s.categoriesForMode, isNull);
    });

    test('basta manda rondas y categorías, pero no dirección ni categoría', () {
      final s = _editor(GameMode.basta, bastaCategories: const ['Animal'])
          .copyWith(rounds: 10);
      expect(s.directionForMode, isNull);
      expect(s.categoryForMode, isNull);
      expect(s.roundsForMode, 10);
      expect(s.categoriesForMode, ['Animal']);
    });

    test('basta sin categorías manda null (no una lista vacía)', () {
      expect(_editor(GameMode.basta).categoriesForMode, isNull);
    });
  });

  group('RoomConfigState.fromRoom', () {
    Room bastaRoom({List<String> categories = const []}) => Room.basta(
          id: 'r1',
          hostId: 'h',
          hostName: 'Ana',
          mode: GameMode.basta,
          code: 'K3QZ',
          maxPlayers: 6,
          timerSeconds: 95,
          createdAt: 0,
          rounds: 10,
          categories: categories,
          visibility: RoomVisibility.private,
        );

    test('vuelca los ajustes y ajusta el tiempo a la opción más cercana', () {
      final s = _editor(GameMode.sprint, editingRoomId: 'r1')
          .fromRoom(bastaRoom(categories: const ['Fruta']));

      expect(s.loading, isFalse);
      expect(s.mode, GameMode.basta);
      // 95 s no es una opción del editor: cae en 90.
      expect(s.timerSeconds, 90);
      expect(s.maxPlayers, 6);
      expect(s.visibility, RoomVisibility.private);
      expect(s.rounds, 10);
      expect(s.bastaCategories, ['Fruta']);
    });

    test('una sala de basta sin categorías usa las por defecto inyectadas', () {
      final s = _editor(GameMode.sprint, editingRoomId: 'r1')
          .fromRoom(bastaRoom(), bastaFallback: const ['Animal', 'Comida']);

      expect(s.bastaCategories, ['Animal', 'Comida']);
    });
  });

  group('PracticeConfigController', () {
    test('el basta arranca con las categorías por defecto de la clave', () {
      final ctrl = PracticeConfigController(
        const PracticeConfigKey(
          mode: GameMode.basta,
          bastaDefaults: ['Animal', 'Comida'],
        ),
      );
      expect(ctrl.state.categories, ['Animal', 'Comida']);
      ctrl.dispose();
    });

    test('sprint y duelo ignoran las categorías por defecto', () {
      final ctrl = PracticeConfigController(
        const PracticeConfigKey(
          mode: GameMode.duel,
          bastaDefaults: ['Animal'],
        ),
      );
      expect(ctrl.state.categories, isEmpty);
      // El duelo son 20 s nativos: se ajusta al mínimo del editor.
      expect(ctrl.state.timerSeconds, 30);
      ctrl.dispose();
    });

    test('añadir dedupe y quitar funcionan sobre el estado', () {
      final ctrl = PracticeConfigController(
        const PracticeConfigKey(mode: GameMode.basta),
      );

      expect(ctrl.addCategory(' Animal '), isTrue);
      expect(ctrl.addCategory('Animal'), isFalse);
      expect(ctrl.addCategory('  '), isFalse);
      expect(ctrl.state.categories, ['Animal']);

      ctrl.removeCategory('Animal');
      expect(ctrl.state.categories, isEmpty);
      ctrl.dispose();
    });

    test('routeArgs no arrastra categorías fuera del basta', () {
      final ctrl = PracticeConfigController(
        const PracticeConfigKey(mode: GameMode.sprint),
      );
      ctrl.addCategory('Animal');

      expect(ctrl.routeArgs.mode, GameMode.sprint);
      expect(ctrl.routeArgs.config.categories, isEmpty);
      ctrl.dispose();
    });

    test('claves con las mismas categorías por defecto son la misma clave', () {
      const a = PracticeConfigKey(
        mode: GameMode.basta,
        bastaDefaults: ['Animal', 'Comida'],
      );
      final b = PracticeConfigKey(
        mode: GameMode.basta,
        bastaDefaults: ['Animal', 'Comida'].toList(),
      );
      // Sin esto la familia crearía un editor nuevo en cada rebuild y perdería
      // lo que el jugador llevara configurado.
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
