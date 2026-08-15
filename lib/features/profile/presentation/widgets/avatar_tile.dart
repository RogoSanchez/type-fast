import 'package:flutter/material.dart';

import '../../../../core/widgets/avatar_icon.dart';
import '../../domain/avatar_options.dart';

/// Tile de un avatar en el grid de selección.
class AvatarTile extends StatelessWidget {
  const AvatarTile({
    super.key,
    required this.option,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final AvatarOption option;
  final bool selected;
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
            AvatarIcon(avatarId: option.id, size: 56),
            const SizedBox(height: 8),
            
          ],
        ),
      ),
    );
  }
}