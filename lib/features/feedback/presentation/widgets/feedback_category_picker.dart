import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/feedback_draft.dart';

/// Selector brutalista de la categoría del feedback: una chapa por categoría,
/// la activa se rellena con el acento cian y gana sombra dura.
class FeedbackCategoryPicker extends StatelessWidget {
  const FeedbackCategoryPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final FeedbackCategory selected;
  final ValueChanged<FeedbackCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final category in FeedbackCategory.values) ...[
          if (category != FeedbackCategory.values.first)
            const SizedBox(width: 10),
          Expanded(
            child: _chip(
              context,
              category,
              icon: switch (category) {
                FeedbackCategory.bug => Icons.bug_report_outlined,
                FeedbackCategory.idea => Icons.lightbulb_outline,
                FeedbackCategory.other => Icons.more_horiz,
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _chip(
    BuildContext context,
    FeedbackCategory category, {
    required IconData icon,
  }) {
    final isSelected = category == selected;
    return GestureDetector(
      onTap: () => onSelected(category),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryContainer
              : AppColors.surfaceContainer,
          border: Border.all(
            color: AppColors.stroke,
            width: isSelected ? 4 : 3,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: AppColors.shadow,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 6),
            Text(
              switch (category) {
                FeedbackCategory.bug => context.l10n.feedbackCategoryBug,
                FeedbackCategory.idea => context.l10n.feedbackCategoryIdea,
                FeedbackCategory.other => context.l10n.feedbackCategoryOther,
              }.toUpperCase(),
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: isSelected
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}