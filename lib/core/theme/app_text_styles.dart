import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const _mono = 'JetBrainsMono';

  static const roomTitle = TextStyle(
    fontFamily: _mono,
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );

  static const roomDesc = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  static const divider = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
  );

  static const buttonBase = TextStyle(
    fontWeight: FontWeight.w800,
    letterSpacing: 1,
  );

  static const cardTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  static const cardTag = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.background,
  );

  static const cardDesc = TextStyle(
    fontSize: 12,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );
}
