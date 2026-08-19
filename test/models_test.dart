import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/matchmaking/data/repositories/firebase_match_repository.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/matchmaking/domain/entities/translation_round.dart';

void main() {
  group('PlayerState', () {
    test('round-trip json', () {
      const state = PlayerState(
        displayName: 'Ana',
        progress: 0.5,
        currentIndex: 12,
        errors: 2,
        wpm: 63.2,
        finished: false,
        finishTimestamp: 0,
        score: 12,
        skips: 3,
      );
      final restored = PlayerState.fromJson(state.toJson());
      expect(restored, state);
      expect(restored.skips, 3);
    });

    test('copyWith actualiza campos', () {
      const state = PlayerState();
      final updated = state.copyWith(errors: 3, wpm: 55);
      expect(updated.errors, 3);
      expect(updated.wpm, 55);
      expect(updated.displayName, '');
    });
  });

  group('Match', () {
    test('fromJson sin wordList ni players usa defaults', () {
      final match = Match.fromJson(const {
        'matchId': 'm1',
        'mode': 'sprint',
        'status': 'playing',
        'durationSeconds': 60,
      });
      expect(match.matchId, 'm1');
      expect(match.mode, GameMode.sprint);
      expect(match.isPlaying, isTrue);
      // La variante del modo sprint expone `wordList` (default vacío).
      expect((match as SprintMatch).wordList, isEmpty);
      expect(match.players, isEmpty);
    });

    test('fromJson con players anidados', () {
      final match = Match.fromJson({
        'matchId': 'm2',
        'mode': 'duel',
        'players': {
          'u1': {
            'displayName': 'Ana',
            'progress': 0.3,
            'wpm': 40.0,
          },
        },
      });
      expect(match.mode, GameMode.duel);
      expect(match.players['u1']?.displayName, 'Ana');
      expect(match.players['u1']?.progress, 0.3);
    });

    test('fromJson con rounds anidados en lista (tipos de Firebase)', () {
      // Firebase Realtime DB entrega mapas como `Map<Object?, Object?>`
      // dentro de las listas; `deepStringMap` debe convertirlos antes de
      // que freezed los deserialice. Regresión del crash en duel_screen.
      final raw = <Object?, Object?>{
        'matchId': 'm5',
        'mode': 'duel',
        'dictDirection': 'es-en',
        'rounds': <Object?>[
          <Object?, Object?>{
            'prompt': 'casa',
            'answers': <Object?>['house', 'home'],
            'category': 'sustantivos',
          },
        ],
      };
      final cleaned = FirebaseMatchRepository.deepStringMap(raw as Map);
      final match = Match.fromJson(cleaned).copyWith(matchId: 'm5');
      // El discriminador 'duel' reconstruye la variante DuelMatch.
      final duel = match as DuelMatch;
      expect(duel.rounds, hasLength(1));
      expect(duel.rounds.first.prompt, 'casa');
      expect(duel.rounds.first.answers, ['house', 'home']);
      expect(duel.rounds.first.accepts('HOME'), isTrue);
    });

    test('copyWith mantiene matchId al cambiar status', () {
      final match = Match.fromJson(const {'matchId': 'm3', 'mode': 'sprint'});
      final playing = match.copyWith(status: 'playing');
      expect(playing.matchId, 'm3');
      expect(playing.isPlaying, isTrue);
    });

    test('round-trip json con rondas de traducción y dirección', () {
      final match = Match.duel(
        matchId: 'm4',
        mode: GameMode.duel,
        dictDirection: 'en-es',
        rounds: const [
          TranslationRound(
            prompt: 'run',
            answers: ['correr', 'correr rápido'],
            category: 'verbos',
          ),
        ],
      );
      // Codificación real: jsonEncode resuelve el toJson anidado de las rondas.
      final restored = Match.fromJson(
        jsonDecode(jsonEncode(match.toJson())) as Map<String, dynamic>,
      );
      // `Match.fromJson` despacha por `mode` y restaura la variante duelo.
      final duel = restored as DuelMatch;
      expect(duel.mode, GameMode.duel);
      expect(duel.dictDirection, 'en-es');
      expect(duel.direction.label, 'EN → ES');
      expect(duel.rounds.length, 1);
      expect(duel.rounds.first.prompt, 'run');
      expect(duel.rounds.first.answers, ['correr', 'correr rápido']);
      expect(duel.rounds.first.accepts('CORRER'), isTrue);
      expect(duel.rounds.first.accepts('saltar'), isFalse);
    });
  });

  group('GameMode', () {
    test('fromName y name', () {
      expect(GameMode.fromName('duel'), GameMode.duel);
      expect(GameMode.fromName('sprint'), GameMode.sprint);
      expect(GameMode.fromName(null), GameMode.sprint);
      expect(GameMode.sprint.name, 'sprint');
      expect(GameMode.duel.defaultDuration, 20);
      expect(GameMode.sprint.defaultDuration, 60);
    });
  });
}
