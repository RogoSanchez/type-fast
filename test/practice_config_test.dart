import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/features/matchmaking/application/practice_config.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';

void main() {
  group('PracticeConfig.forMode', () {
    test('sprint: el tiempo se redondea a la opción más cercana (60s nativo)',
        () {
      final cfg = PracticeConfig.forMode(GameMode.sprint);
      expect(cfg.timerSeconds, 60);
      expect(cfg.direction, TranslationDirection.esToEn);
      expect(cfg.category, '');
    });

    test('duel: el tiempo por defecto (20s) cae al mínimo de 30s', () {
      final cfg = PracticeConfig.forMode(GameMode.duel);
      expect(cfg.timerSeconds, 30);
      expect(cfg.direction, TranslationDirection.esToEn);
      expect(cfg.category, '');
    });
  });

  test('copyWith solo modifica los campos indicados', () {
    const cfg = PracticeConfig(timerSeconds: 30);
    final updated = cfg.copyWith(
      timerSeconds: 90,
      direction: TranslationDirection.enToEs,
      category: 'verbos',
    );
    expect(updated.timerSeconds, 90);
    expect(updated.direction, TranslationDirection.enToEs);
    expect(updated.category, 'verbos');
    expect(cfg.timerSeconds, 30); // original intacto
  });
}
