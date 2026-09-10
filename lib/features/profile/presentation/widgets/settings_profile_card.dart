import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';

/// Tarjeta de nombre visible: caja de icono + campo + botón guardar.
///
/// Intersección mockup ↔ pantalla actual: el mockup muestra avatar,
/// input con contador `x/24` y botón `GUARDAR NOMBRE`; la pantalla ya
/// tenía `TextField(maxLength: 24)` + `settingsSaveName`. Se conserva
/// esa lógica y se le da el estilo `NeoBox` (borde negro 4px + sombra).
class SettingsProfileCard extends StatelessWidget {
  const SettingsProfileCard({
    super.key,
    required this.controller,
    required this.canSave,
    required this.saveLabel,
    required this.onChanged,
    required this.onSave,
  });

  final TextEditingController controller;
  final bool canSave;
  final String saveLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final count = controller.text.trim().length;

    return NeoBox(
      color: AppColors.surfaceContainerLow,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.shadow,
                  border: Border.all(
                    color: AppColors.primaryContainer,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.primaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '$count/24',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        border: Border.all(color: AppColors.stroke, width: 2),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        controller: controller,
                        maxLength: 24,
                        buildCounter:
                            (
                              _, {
                              required currentLength,
                              required isFocused,
                              maxLength,
                            }) => null,
                        textInputAction: TextInputAction.done,
                        onChanged: onChanged,
                        onSubmitted: (_) {
                          if (canSave) onSave();
                        },
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.tertiary,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          NeoButton(
            label: saveLabel,
            icon: Icons.save_outlined,
            expand: true,
            backgroundColor: AppColors.tertiary,
            foregroundColor: AppColors.onTertiary,
            onPressed: canSave ? onSave : null,
          ),
        ],
      ),
    );
  }
}
