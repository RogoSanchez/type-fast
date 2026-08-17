import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';

/// Caja de saludo: borde negro, sombra 6px, título cian uppercase.
class GreetingBox extends StatelessWidget {
  const GreetingBox({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surface,
      offset: 6,
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            context.l10n.matchmakingHomeGreetingHello(name.toUpperCase()),
            textAlign: TextAlign.center,
            // style: const TextStyle(
            //   fontFamily: 'JetBrains Mono',
            //   fontSize: 24,
            //   fontWeight: FontWeight.w800,
            //   letterSpacing: -0.5,
            //   color: AppColors.primary,
            // ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.matchmakingHomeSelectMode,
            textAlign: TextAlign.center,
            // style: TextStyle(
            //   fontFamily: 'JetBrains Mono',
            //   fontSize: 12,
            //   fontWeight: FontWeight.w700,
            //   letterSpacing: 2,
            //   color: AppColors.onSurfaceVariant,
            // ),
          ),
        ],
      ),
    );
  }
}