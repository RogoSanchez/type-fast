import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../domain/avatar_options.dart';

/// Tile de un avatar en el grid de selección.
///
/// Cuando [unlocked] es `false` se atenúa el ícono y se muestra el precio
/// con un candado; el `onTap` sigue disparando (la pantalla decide si abre
/// el diálogo de compra o selecciona directamente).
class AvatarTile extends StatelessWidget {
  const AvatarTile({
    super.key,
    required this.option,
    required this.selected,
    required this.unlocked,
    required this.accent,
    required this.onTap,
  });

  final AvatarOption option;
  final bool selected;
  final bool unlocked;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF151A24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? accent : Colors.white12,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Opacity(
              opacity: unlocked ? 1 : 0.4,
              child: AvatarIcon(avatarId: option.id, size: 56),
            ),
            const SizedBox(height: 8),
            if (!unlocked)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, size: 14, color: AppColors.tertiary),
                  const SizedBox(width: 4),
                  Text(
                    '${option.price}',
                    style: const TextStyle(
                      color: AppColors.tertiary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}