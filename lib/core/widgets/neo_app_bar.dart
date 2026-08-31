import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// /// Barra superior plana (TYPE_FÁST) con borde negro inferior de 4px.
// ///
// /// El `leading`/`trailing` pueden ser `null` (se reserva el espacio para
// /// mantener el título centrado) o un `IconButton`/`NeoIcon`.
// class NeoAppBar extends StatelessWidget {
//   const NeoAppBar({
//     super.key,
//     this.title = 'TYPE FAST',
//     this.leading,
//     this.trailing,
//     this.height = 64,
//     this.titleColor = AppColors.primary,
//     this.showTrailing = true,
//     this.showLeading = true,
//   });

//   final String title;
//   final Widget? leading;
//   final Widget? trailing;
//   final double height;
//   final Color titleColor;
//   final bool showTrailing;
//   final bool showLeading;

//   @override
//   Widget build(BuildContext context) {
//     const iconSlot = SizedBox(width: 48, height: 48);
//     return Container(
//       height: height,
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: const BoxDecoration(
//         color:AppColors.surface,
//         border: Border(bottom: BorderSide(color: AppColors.stroke, width: 4)),
//       ),
//       child: Row(
//         children: [
//           showLeading ? (leading ?? iconSlot) : const SizedBox(width: 48),
//           Expanded(
//             child: Text(
//               title.toUpperCase(),
//               textAlign: TextAlign.center,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(
//                 fontFamily: 'JetBrains Mono',
//                 fontSize: 20,
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: -0.5,
//                 color: titleColor,
//               ),
//             ),
//           ),
//           showTrailing ? (trailing ?? iconSlot) : const SizedBox(width: 48),
//         ],
//       ),
//     );
//   }
// }




class NeoAppBar extends StatelessWidget implements PreferredSizeWidget {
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
    return AppBar(
      title: Text(
        title,
        style: TextStyle(color: titleColor),
      ),
      centerTitle: true,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.onSurface,
      elevation: 4,
      leading: showLeading ? leading : null,
      actions: showTrailing && trailing != null ? [trailing!] : null,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
