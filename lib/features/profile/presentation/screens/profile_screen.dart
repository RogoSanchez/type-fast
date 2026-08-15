import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../widgets/profile_card.dart';

/// Tab de perfil: avatar actual + nombre y acceso a los 3 submenús
/// (ajustes, cambiar ícono y estadísticas globales), con el estilo
/// brutalista de tarjetas con borde negro y sombra dura.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(userPrefsProvider);
    final user = ref.watch(currentUserProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: prefsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryContainer),
        ),
        error: (e, _) => Center(
          child: Text(
            'Error: $e',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              color: AppColors.error,
            ),
          ),
        ),
        data: (prefs) {
          final isConnected = user != null && !user.isGuest;
          final displayName = isConnected
              ? (user.displayName.trim().isNotEmpty
                    ? user.displayName
                    : prefs.displayName)
              : _resolveLocalName(prefs.displayName, user);
          final avatarId = isConnected ? user.avatarId : prefs.avatarId;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                // Cabecera: avatar en caja brutalista + nombre.
                Center(
                  child: Column(
                    children: [
                      Transform.rotate(
                        angle: -0.03,
                        child: NeoBox(
                          width: 96,
                          height: 96,
                          color: AppColors.surface,
                          offset: 4,
                          alignment: Alignment.center,
                          child: AvatarIcon(avatarId: avatarId, size: 56),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        displayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user == null || user.isGuest
                            ? 'CUENTA INVITADA'
                            : 'CUENTA CONECTADA',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                ProfileCard(
                  title: 'Ajustes generales',
                  subtitle: 'Nombre, sonido y sesión',
                  icon: Icons.settings,
                  accent: AppColors.primaryContainer,
                  onTap: () => context.push('/profile/settings'),
                ),
                const SizedBox(height: 16),
                ProfileCard(
                  title: 'Cambiar ícono',
                  subtitle: 'Elige tu avatar',
                  icon: Icons.face_retouching_natural,
                  accent: AppColors.secondary,
                  onTap: () => context.push('/profile/avatar'),
                ),
                const SizedBox(height: 16),
                ProfileCard(
                  title: 'Estadísticas globales',
                  subtitle: 'WPM, precisión y victorias',
                  icon: Icons.bar_chart,
                  accent: AppColors.tertiary,
                  onTap: () => context.push('/profile/stats'),
                ),
                ProfileCard(
                  title: 'Feedback',
                  subtitle: 'Envíanos tu opinión',
                  icon: Icons.feedback,
                  accent: AppColors.secondaryContainer,
                  onTap: () => context.push('/profile/feedback'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Nombre para invitados (sin nube): prioriza el local de Hive; si está
  /// vacío usa el de la cuenta anónima; último recurso: 'Jugador'.
  String _resolveLocalName(String prefsName, UserProfile? user) {
    if (prefsName.trim().isNotEmpty) return prefsName;
    if (user != null && user.displayName.trim().isNotEmpty) {
      return user.displayName;
    }
    return 'Jugador';
  }
}
