import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Icono de la barra superior con feedback hover/press brutalista.
class NeoIcon extends StatelessWidget {
  const NeoIcon({super.key, required this.icon, this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.zero,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.transparent, width: 2),
          ),
          child: Icon(icon, color: AppColors.onSurface, size: 26),
        ),
      ),
    );
  }
}
