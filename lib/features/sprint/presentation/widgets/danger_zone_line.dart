import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';

/// Línea "Danger Zone" punteada en el borde inferior del área de juego.
class DangerZoneLine extends StatelessWidget {
  const DangerZoneLine({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 8,
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.error, width: 6)),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 14,
              color: AppColors.error,
            ),
            const SizedBox(width: 6),
            Text(
              context.l10n.dangerZoneLabel,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: AppColors.error,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.warning_amber_rounded,
              size: 14,
              color: AppColors.error,
            ),
          ],
        ),
      ],
    );
  }
}
