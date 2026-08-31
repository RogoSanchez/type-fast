import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'core/ads/banner_ad_controller.dart';
import 'core/providers.dart';
import 'core/theme/app_colors.dart';

/// Shell principal de la app (T5): el `Scaffold` exterior que envuelve a las
/// 3 ramas del bottom nav, rediseñado con el sistema **Overdrive Mono**.
///
/// - **Top bar**: `TYPE_FAST` + iconos, borde negro inferior de 4px.
/// - **Fondo**: dot-grid comic (`NeoBackground`).
/// - **Bottom nav**: brutalista, el tab activo es una "chapa" cian con borde
///   negro y sombra dura que parece despegarse del resto.
///
/// El `Scaffold` de aquí es el único que pinta la navegación. Cada tab es un
/// `Navigator` independiente del `StatefulNavigationShell`, así que su estado
/// se conserva al alternar tabs. Las pantallas full-screen (lobby, salas,
/// partidas…) son rutas top-level y se renderizan POR ENCIMA del shell.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  /// Shell de navegación con estado provisto por `StatefulShellRoute`.
  final StatefulNavigationShell navigationShell;

  /// Cambia de tab. Al re-tocar el tab actual se reinicia su sub-stack a la
  /// ruta inicial de la rama (patrón recomendado por go_router).
  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(child: navigationShell),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _ShellBannerAd(),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border:
                    Border(top: BorderSide(color: AppColors.stroke, width: 4)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 72,
                  child: Row(
                    children: [
                      _ShellTab(
                        icon: Icons.bolt,
                        // label: context.l10n.shellTabHome,
                        active: navigationShell.currentIndex == 0,
                        onTap: () => _onTap(0),
                      ),
                      _ShellTab(
                        icon: Icons.history,
                        // label: context.l10n.shellTabHistory,
                        active: navigationShell.currentIndex == 1,
                        onTap: () => _onTap(1),
                      ),
                      _ShellTab(
                        icon: Icons.person,
                        // label: context.l10n.shellTabProfile,
                        active: navigationShell.currentIndex == 2,
                        onTap: () => _onTap(2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner ad no intrusivo encima del bottom nav: solo ocupa espacio si
/// realmente cargó un anuncio.
class _ShellBannerAd extends ConsumerWidget {
  const _ShellBannerAd();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bannerAdControllerProvider);
    if (state is! BannerAdLoaded) return const SizedBox.shrink();

    return Container(
      color: Colors.transparent,
      width: double.infinity,
      child: SizedBox(
        height: state.ad.size.height.toDouble(),
        width: state.ad.size.width.toDouble(),
        child: AdWidget(ad: state.ad),
      ),
    );
  }
}

/// Un tab del bottom nav brutalista: el activo se convierte en una "chapa"
/// cian con borde negro y sombra dura, despegada ligeramente del resto.
class _ShellTab extends StatelessWidget {
  const _ShellTab({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.onPrimary : AppColors.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, active ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            border: Border.all(
              color: active ? AppColors.stroke : Colors.transparent,
              width: 2,
            ),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: AppColors.shadow,
                      offset: Offset(4, 4),
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              
            ],
          ),
        ),
      ),
    );
  }
}
