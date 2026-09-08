import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Barra superior del podio LAN (de `code.html`): trofeo + `PODIO LAN` +
/// badge de conteo `N/N`.
///
/// Sin lógica: el conteo sale de `view.entries.length` en la pantalla.
class LanResultHeader extends StatelessWidget {
  const LanResultHeader({super.key, required this.playerCount});

  final int playerCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.stroke, width: 2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: AppColors.primaryContainer,
                size: 20,
              ),
              SizedBox(width: 8),
              Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    color: AppColors.onSurface,
                  ),
                  children: [
                    TextSpan(text: 'PODIO '),
                    TextSpan(
                      text: 'LAN',
                      style: TextStyle(color: AppColors.primaryContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border.all(color: AppColors.stroke, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$playerCount/$playerCount JUGADORES',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
