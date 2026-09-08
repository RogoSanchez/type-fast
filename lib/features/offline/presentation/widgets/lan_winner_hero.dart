import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Hero compacto del ganador LAN (de `code.html`): badge, chip `★ 1º`,
/// nombre, subtítulo y puntos a la derecha. En empate muestra handshake.
///
/// Props puras ya formateadas desde `LanResultView`, sin lógica.
class LanWinnerHero extends StatelessWidget {
  const LanWinnerHero({
    super.key,
    required this.displayName,
    required this.subtitle,
    required this.scoreText,
    required this.pointsLabel,
    required this.isDraw,
  });

  final String displayName;
  final String subtitle;
  final String scoreText;
  final String pointsLabel;
  final bool isDraw;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        border: Border.all(color: AppColors.tertiary, width: 3),
        boxShadow: const [AppHardShadow.offset],
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -12,
            bottom: -16,
            child: Icon(
              Icons.emoji_events,
              size: 64,
              color: Color(0x0DFFFFFF),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.tertiary,
                        border: Border.all(
                          color: AppColors.stroke,
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            offset: Offset(2, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        isDraw ? Icons.handshake : Icons.military_tech,
                        color: AppColors.stroke,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.tertiary,
                              border: Border.all(
                                color: AppColors.stroke,
                              ),
                            ),
                            child: const Text(
                              '★ 1º',
                              style: TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: AppColors.stroke,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    scoreText,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.tertiary,
                      shadows: [
                        Shadow(
                          color: AppColors.shadow,
                          offset: Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    pointsLabel,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
