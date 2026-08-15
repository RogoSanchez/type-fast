import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../auth/domain/entities/user_profile.dart';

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
  static const _delay = Duration(milliseconds: 1200);
  static const _accent = AppColors.primaryContainer;

  Timer? _timer;
  bool _delayElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_delay, _onDelayElapsed);
    ref.listenManual(
      currentUserProvider,
      (prev, next) => _onAuthStateResolved(next),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onDelayElapsed() {
    if (!mounted) return;
    setState(() => _delayElapsed = true);
    _onAuthStateResolved(ref.read(currentUserProvider));
  }

  void _onAuthStateResolved(AsyncValue<UserProfile?> authState) {
    if (_navigated || !_delayElapsed || !context.mounted) return;
    if (authState.isLoading || authState.isRefreshing) return;

    _navigated = true;
    if (authState.valueOrNull != null) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(currentUserProvider);
    final showLoader = _delayElapsed && authState.isLoading;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: NeoBackground(
        mode: NeoBgMode.dots,
        spacing: 16,
        color: AppColors.surfaceVariant,
        child: SafeArea(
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
                            'assets/typefast.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      NeoHeroText(
                        'TYPE FAST',
                        fontSize: width < 380 ? 38 : 48,
                        color: AppColors.primaryContainer,
                        shadow: 5,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'TECLEA. COMPITE. GANA.',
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
      ),
    );
  }
}
