import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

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
            '¡HOLA, ${name.toUpperCase()}!',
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
          const Text(
            'SELECCIONA UN MODO',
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