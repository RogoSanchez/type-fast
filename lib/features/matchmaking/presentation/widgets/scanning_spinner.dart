import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Spinner "escaneando": icono de recarga rotando continuamente.
class ScanningSpinner extends StatefulWidget {
  const ScanningSpinner({super.key});

  @override
  State<ScanningSpinner> createState() => _ScanningSpinnerState();
}

class _ScanningSpinnerState extends State<ScanningSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Transform.rotate(
        angle: _ctrl.value * math.pi * 2,
        child: const Icon(
          Icons.refresh,
          size: 40,
          color: AppColors.primaryContainer,
        ),
      ),
    );
  }
}