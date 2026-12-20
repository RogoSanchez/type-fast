import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/neo_box.dart';

class RoomEntryHeader extends StatelessWidget {
  const RoomEntryHeader({
    super.key,
    required this.accent,
    required this.icon,
    required this.iconColor,
    required this.titleUpper,
    required this.description,
  });

  final Color accent;
  final IconData icon;
  final Color iconColor;
  final String titleUpper;
  final String description;

  static const _titleStyle = AppTextStyles.roomTitle;
  static const _descStyle = AppTextStyles.roomDesc;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: NeoBox(
        width: double.infinity,
        color: AppColors.surfaceContainer,
        offset: 0,
        borderWidth: 4,
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeoBox(
              width: 80,
              height: 80,
              color: accent,
              offset: 4,
              alignment: Alignment.center,
              child: Icon(icon, size: 48, color: iconColor),
            ),
            const SizedBox(height: 20),
            Text(
              titleUpper,
              style: _titleStyle.copyWith(color: accent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center, style: _descStyle),
          ],
        ),
      ),
    );
  }
}
