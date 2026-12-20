import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/audio/neo_button_sound.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';

class ModeCard extends StatefulWidget {
  const ModeCard({super.key, required this.mode});

  final GameMode mode;

  @override
  State<ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<ModeCard> {
  bool _pressed = false;

  GameMode get mode => widget.mode;

  bool get _isDuel => mode == GameMode.duel;
  bool get _isBasta => mode == GameMode.basta;

  Color get _accent => _isDuel
      ? AppColors.error
      : (_isBasta ? AppColors.tertiary : AppColors.primary);

  Color get _boxColor => _isDuel
      ? AppColors.errorContainer
      : (_isBasta ? AppColors.tertiaryContainer : AppColors.primaryContainer);

  Color get _boxText => _isDuel
      ? AppColors.onErrorContainer
      : (_isBasta
            ? AppColors.onTertiaryContainer
            : AppColors.onPrimaryContainer);

  String _title(BuildContext context) => switch (mode) {
    GameMode.duel => context.l10n.matchmakingHomeModeDuelTitle,
    GameMode.basta => context.l10n.matchmakingHomeModeBastaTitle,
    GameMode.sprint => context.l10n.matchmakingHomeModeSprintTitle,
  };

  String _description(BuildContext context) => switch (mode) {
    GameMode.duel => context.l10n.matchmakingHomeModeDuelDescription,
    GameMode.basta => context.l10n.matchmakingHomeModeBastaDescription,
    GameMode.sprint => context.l10n.matchmakingHomeModeSprintDescription,
  };

  static const _titleStyle = AppTextStyles.cardTitle;
  static const _tagStyle = AppTextStyles.cardTag;
  static const _descStyle = AppTextStyles.cardDesc;

  @override
  Widget build(BuildContext context) {
    final titleUpper = _title(context).toUpperCase();
    final tagLabel = _isDuel
        ? '${context.l10n.matchmakingHomeModeDuelTag} '
        : (!_isBasta ? context.l10n.roomEntryModeSprintTitle : 'Classic');

    final content = Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.stroke, width: 4),
        boxShadow: [
          if (!_pressed) AppHardShadow.offsetMd,
        ],
      ),
      child: Row(
        children: [
          NeoBox(
            width: 80,
            height: 80,
            color: _boxColor,
            offset: 4,
            alignment: Alignment.center,
            child: Icon(
              _isDuel
                  ? Icons.sports_kabaddi
                  : (_isBasta ? Icons.category_outlined : Icons.timer),
              size: 40,
              color: _boxText,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleUpper,
                  textAlign: TextAlign.center,
                  style: _titleStyle.copyWith(color: _accent),
                ),
                const SizedBox(height: 8),
                NeoBox(
                  color: _isDuel
                      ? AppColors.error
                      : _isBasta
                      ? AppColors.tertiary
                      : AppColors.primary,
                  offset: 2,
                  padding: const EdgeInsets.fromLTRB(6, 3, 6, 3),
                  child: Text(
                    tagLabel,
                    textAlign: TextAlign.center,
                    style: _tagStyle,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _description(context),
                  textAlign: TextAlign.left,
                  style: _descStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        NeoButtonSound.play();
        context.push('/room-entry', extra: mode);
      },
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        tween: Tween<double>(begin: 0, end: _pressed ? 1 : 0),
        builder: (context, t, child) {
          final d = 4 * t;
          return Transform.translate(offset: Offset(d, d), child: child);
        },
        child: content,
      ),
    );
  }
}
