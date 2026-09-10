import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Pie de ayuda: el aviso de datos locales que ya existía
/// (`settingsLocalDataNotice`) con el estilo del footer del mockup
/// (chapa oscura con icono `info` en cian).
///
/// No se replica el texto de build (`TYPE_FÁST ENGINE…`): no existe en
/// la pantalla actual.
class SettingsInfoFooter extends StatelessWidget {
  const SettingsInfoFooter({super.key, required this.notice});

  final String notice;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        NeoBox(
          color: AppColors.surfaceContainerLow,
          offset: 2,
          borderWidth: 2,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  notice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
