import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Barra superior plana (TYPE_FÁST) con borde negro inferior de 4px.
///
/// El `leading`/`trailing` pueden ser `null` (se reserva el espacio para
/// mantener el título centrado) o un `IconButton`/`NeoIcon`.
class NeoAppBar extends StatelessWidget {
  const NeoAppBar({
    super.key,
    this.title = 'TYPE FAST',
    this.leading,
    this.trailing,
    this.height = 64,
    this.titleColor = AppColors.primary,
    this.showTrailing = true,
    this.showLeading = true,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final double height;
  final Color titleColor;
  final bool showTrailing;
  final bool showLeading;

  @override
  Widget build(BuildContext context) {
    const iconSlot = SizedBox(width: 48, height: 48);
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.stroke, width: 4)),
      ),
      child: Row(
        children: [
          showLeading ? (leading ?? iconSlot) : const SizedBox(width: 48),
          Expanded(
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
                letterSpacing: -0.5,
                color: titleColor,
              ),
            ),
          ),
          showTrailing ? (trailing ?? iconSlot) : const SizedBox(width: 48),
        ],
      ),
    );
  }
}
