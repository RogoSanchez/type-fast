import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/neo_button.dart';

class RoomEntryActions extends StatelessWidget {
  const RoomEntryActions({
    super.key,
    required this.accent,
    required this.createLabel,
    required this.joinLabel,
    required this.practiceLabel,
    required this.createBackground,
    required this.createForeground,
    required this.onCreate,
    required this.onJoin,
    required this.onPractice,
  });

  final Color accent;
  final String createLabel;
  final String joinLabel;
  final String practiceLabel;
  final Color createBackground;
  final Color createForeground;
  final VoidCallback onCreate;
  final VoidCallback onJoin;
  final VoidCallback onPractice;

  static const _dividerStyle = AppTextStyles.divider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NeoButton(
          label: createLabel,
          icon: Icons.add,
          expand: true,
          backgroundColor: createBackground,
          foregroundColor: createForeground,
          onPressed: onCreate,
        ),
        const SizedBox(height: 16),
        NeoButton(
          label: joinLabel,
          icon: Icons.login,
          expand: true,
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.onSurface,
          onPressed: onJoin,
        ),
        const SizedBox(height: 32),
        Align(
          alignment: Alignment.center,
          child: Text(
            '-----------------------------------------------------',
            style: _dividerStyle.copyWith(color: accent),
          ),
        ),
        const SizedBox(height: 12),
        NeoButton(
          label: practiceLabel,
          icon: Icons.person,
          expand: true,
          backgroundColor: AppColors.surface,
          foregroundColor: accent,
          onPressed: onPractice,
        ),
      ],
    );
  }
}
