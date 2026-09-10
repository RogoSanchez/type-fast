import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Esqueleto con las mismas alturas del contenido real de Perfil: reserva
/// el layout en el primer frame para que no haya salto cuando llegan
/// los datos. No incluye SVG ni rotación (lo pesado).
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  static const _box = AppColors.surfaceContainerHigh;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: const [
          SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                NeoBox(
                  color: Color.fromARGB(255, 27, 26, 25),
                  offset: 6,
                  padding: EdgeInsets.all(24),
                  width: double.infinity,
                  child: SizedBox(height: 22),
                ),
                SizedBox(height: 16),
                NeoBox(
                  width: 96,
                  height: 96,
                  color: _box,
                  offset: 4,
                  alignment: Alignment.center,
                  child: SizedBox(width: 56, height: 56),
                ),
                SizedBox(height: 12),
                NeoBox(
                  color: _box,
                  offset: 0,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: SizedBox(width: 48, height: 18),
                ),
                SizedBox(height: 16),
                NeoBox(
                  color: _box,
                  offset: 0,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: SizedBox(width: 160, height: 26),
                ),
                SizedBox(height: 4),
                NeoBox(
                  color: _box,
                  offset: 0,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: SizedBox(width: 120, height: 12),
                ),
              ],
            ),
          ),
          SizedBox(height: 36),
          NeoBox(
            color: _box,
            offset: 4,
            padding: EdgeInsets.all(16),
            child: SizedBox(height: 44),
          ),
          SizedBox(height: 16),
          NeoBox(
            color: _box,
            offset: 4,
            padding: EdgeInsets.all(16),
            child: SizedBox(height: 44),
          ),
          SizedBox(height: 16),
          NeoBox(
            color: _box,
            offset: 4,
            padding: EdgeInsets.all(16),
            child: SizedBox(height: 44),
          ),
          SizedBox(height: 16),
          NeoBox(
            color: _box,
            offset: 4,
            padding: EdgeInsets.all(16),
            child: SizedBox(height: 44),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}
