import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../application/splash_controller.dart';

/// Pantalla de carga principal (splash), con el branding brutalista de
/// TypeFast: logo en caja rotada + título hero cian con sombra dura.
///
/// Muestra el branding con un fade-in y, a los ~1.2s, redirige según la
/// sesión: usuario autenticado → `/home`; sin sesión → `/login`.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _accent = AppColors.primaryContainer;

  @override
  Widget build(BuildContext context) {
    // Toda la política de arranque (delay mínimo, timeout de red y destino)
    // vive en `SplashController`: aquí solo se navega al destino que emite.
    ref.listen<SplashDestination>(splashControllerProvider, (_, destination) {
      if (!context.mounted) return;
      switch (destination) {
        case SplashDestination.waiting:
          break;
        case SplashDestination.home:
          context.go('/home');
        case SplashDestination.login:
          context.go('/login');
      }
    });

    final showLoader =
        ref.watch(splashControllerProvider) == SplashDestination.waiting;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: Column(
                  children: [
                    Transform.rotate(
                      angle: -0.05,
                      child: NeoBox(
                        width: 104,
                        height: 104,
                        color: AppColors.primaryContainer,
                        offset: 4,
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/typefast.webp',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    NeoHeroText(
                      context.l10n.splashTitle,
                      fontSize: width < 380 ? 38 : 48,
                      color: AppColors.primaryContainer,
                      shadow: 5,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.splashTagline,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 56),
              SizedBox(
                width: 24,
                height: 24,
                child: showLoader
                    ? const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: _accent,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
