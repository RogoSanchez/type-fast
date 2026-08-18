import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../application/practice_config.dart';
import '../../domain/entities/game_mode.dart';
import '../widgets/option_row.dart';
import '../widgets/setting_box.dart';

/// Configuración de una sesión de práctica (un jugador, sin red).
///
/// Reutiliza las opciones de la creación de sala que aplican a un solo
/// jugador: el tiempo de partida (ambos modos) y, solo en el modo Duelo, la
/// dirección del diccionario y la categoría. NO muestra jugadores ni
/// visibilidad (no tienen sentido en práctica).
class PracticeConfigScreen extends ConsumerStatefulWidget {
  const PracticeConfigScreen({super.key, this.mode});

  final GameMode? mode;

  @override
  ConsumerState<PracticeConfigScreen> createState() =>
      _PracticeConfigScreenState();
}

class _PracticeConfigScreenState extends ConsumerState<PracticeConfigScreen> {
  late int _timerSeconds = PracticeConfig.forMode(_mode).timerSeconds;

  TranslationDirection _direction = TranslationDirection.esToEn;
  String _category = ''; // '' = todas las categorías
  List<String> _categories = const [];

  GameMode get _mode => widget.mode ?? GameMode.sprint;

  bool get _isDuel => _mode == GameMode.duel;

  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent =>
      _isDuel ? AppColors.secondary : AppColors.primaryContainer;

  Color get _accentForeground =>
      _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;

  @override
  void initState() {
    super.initState();
    if (_isDuel) _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final names =
          await ref.read(translationDictionaryProvider).categoryNames(_direction);
      if (mounted && names.isNotEmpty) setState(() => _categories = names);
    } catch (_) {}
  }

  void _start() {
    final cfg = PracticeConfig(
      timerSeconds: _timerSeconds,
      direction: _direction,
      category: _category,
    );
    context.push('/practice', extra: PracticeRouteArgs(mode: _mode, config: cfg));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.practiceConfigTitle),
      ),
      body:  SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                NeoModeHeader(
                  isDuel: _isDuel,
                  title: _isBasta
                      ? context.l10n.practiceConfigModeBastaTitle
                      : (_isDuel
                          ? context.l10n.practiceConfigModeDuelTitle
                          : context.l10n.practiceConfigModeSprintTitle),
                  description: _isBasta
                      ? context.l10n.practiceConfigModeBastaDescription
                      : (_isDuel
                          ? context.l10n.practiceConfigModeDuelDescription
                          : context.l10n.practiceConfigModeSprintDescription),
                ),
                const SizedBox(height: 20),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.timer_outlined,
                  title: context.l10n.practiceConfigTimerTitle,
                  child: OptionRow<int>(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    options: [
                      for (final t in PracticeConfig.timerOptions)
                        OptionData(value: t, label: '${t}s'),
                    ],
                    selected: _timerSeconds,
                    onSelected: (v) => setState(() => _timerSeconds = v),
                  ),
                ),
                if (_isDuel) ...[
                  const SizedBox(height: 16),
                  SettingBox(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    icon: Icons.translate,
                    title: context.l10n.practiceConfigDirectionTitle,
                    child: OptionRow<TranslationDirection>(
                      accent: _accent,
                      accentForeground: _accentForeground,
                      options: [
                        OptionData(
                          value: TranslationDirection.esToEn,
                          label: context.l10n.practiceConfigDirectionEsToEn,
                        ),
                        OptionData(
                          value: TranslationDirection.enToEs,
                          label: context.l10n.practiceConfigDirectionEnToEs,
                        ),
                      ],
                      selected: _direction,
                      onSelected: (v) {
                        setState(() => _direction = v);
                        _loadCategories();
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SettingBox(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    icon: Icons.category_outlined,
                    title: context.l10n.practiceConfigCategoryTitle,
                    child: _categories.isEmpty
                        ? Text(
                            context.l10n.practiceConfigLoadingCategories,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                              color: AppColors.onSurfaceVariant,
                            ),
                          )
                        : OptionRow<String>(
                            accent: _accent,
                            accentForeground: _accentForeground,
                            options: [
                              OptionData(
                                value: '',
                                label: context.l10n.practiceConfigCategoryAll,
                              ),
                              for (final c in _categories)
                                OptionData(
                                  value: c,
                                  label: TranslationDictionary.categoryLabel(c),
                                ),
                            ],
                            selected: _category,
                            onSelected: (v) =>
                                setState(() => _category = v),
                          ),
                  ),
                ],
                const SizedBox(height: 24),
                NeoButton(
                  label: context.l10n.practiceConfigStart,
                  icon: Icons.play_arrow,
                  expand: true,
                  backgroundColor: _accent,
                  foregroundColor: _accentForeground,
                  onPressed: _start,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
    );
  }
}