import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../../basta/application/basta_defaults.dart';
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

  /// Editor de categorías del modo basta (misma lógica que la creación de
  /// sala): el jugador puede añadir/quitar las categorías de la ronda.
  final TextEditingController _newCategoryCtrl = TextEditingController();

  GameMode get _mode => widget.mode ?? GameMode.sprint;

  bool get _isDuel => _mode == GameMode.duel;

  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent =>
      _isDuel ? AppColors.secondary : AppColors.primaryContainer;

  Color get _accentForeground =>
      _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;

  bool _bastaSeeded = false;

  @override
  void initState() {
    super.initState();
    if (_isDuel) _loadCategories();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `context.l10n` no es accesible en initState; sembramos las categorías
    // por defecto localizadas aquí (una sola vez).
    if (_isBasta && !_bastaSeeded) {
      _bastaSeeded = true;
      _categories = defaultBastaCategories(context.l10n);
    }
  }

  @override
  void dispose() {
    _newCategoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final names =
          await ref.read(translationDictionaryProvider).categoryNames(_direction);
      if (mounted && names.isNotEmpty) setState(() => _categories = names);
    } catch (_) {}
  }

  void _addCategory() {
    final name = _newCategoryCtrl.text.trim();
    if (name.isEmpty || _categories.contains(name)) return;
    setState(() {
      _categories = [..._categories, name];
      _newCategoryCtrl.clear();
    });
  }

  void _removeCategory(String category) {
    setState(() {
      _categories = _categories.where((c) => c != category).toList();
    });
  }

  Widget _buildBastaCategoryEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in _categories)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.only(left: 12, top: 6, bottom: 6, right: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border.all(color: AppColors.stroke, width: 2),
            ),
            child: Row(
              children: [
                Icon(Icons.tag, size: 16, color: _accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    category.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _removeCategory(category),
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _accent,
                      border: Border.all(color: AppColors.stroke, width: 2),
                    ),
                    child: Icon(Icons.remove, size: 16, color: _accentForeground),
                  ),
                ),
              ],
            ),
          ),
        if (_categories.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              context.l10n.practiceConfigEmptyCategoriesHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _newCategoryCtrl,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCategory(),
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: context.l10n.practiceConfigCategoryHint,
                  hintStyle: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.outline,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: const BorderSide(
                      color: AppColors.stroke,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: const BorderSide(
                      color: AppColors.stroke,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: _accent, width: 3),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _addCategory,
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _accent,
                  border: Border.all(color: AppColors.stroke, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Icon(Icons.add, size: 24, color: _accentForeground),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _start() {
    final cfg = PracticeConfig(
      timerSeconds: _timerSeconds,
      direction: _direction,
      category: _category,
      categories: _isBasta ? _categories : const [],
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
                if (_isBasta) ...[
                  const SizedBox(height: 16),
                  SettingBox(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    icon: Icons.category_outlined,
                    title: context.l10n.practiceConfigCategoriesTitle,
                    child: _buildBastaCategoryEditor(),
                  ),
                ],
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