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
      color: const Color.fromARGB(255, 27, 26, 25),
      offset: 6,
      padding: const EdgeInsets.all(24),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            context.l10n.matchmakingHomeGreetingHello(name.toUpperCase()),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 18,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.matchmakingHomeSelectMode,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}