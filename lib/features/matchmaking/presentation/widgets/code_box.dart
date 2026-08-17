import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';

/// Caja del código: chapa brutalista con input centrado y mono espaciado.
class CodeBox extends StatelessWidget {
  const CodeBox({
    super.key,
    required this.controller,
    required this.accent,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final Color accent;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surfaceContainer,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        textCapitalization: TextCapitalization.characters,
        maxLength: 4,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
        ],
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: 14,
          color: AppColors.onSurface,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: context.l10n.joinRoomCodeInputHint,
          hintStyle: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: 14,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        onSubmitted: onSubmitted,
      ),
    );
  }
}