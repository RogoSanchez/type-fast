import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/features/profile/application/profile_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_skeleton.dart';

/// Tab de perfil: avatar actual + nombre y acceso a los 3 submenús
/// (ajustes, cambiar ícono y estadísticas globales), con el estilo
/// brutalista de tarjetas con borde negro y sombra dura.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileViewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LoadingOverlay(
        loading: profileAsync.isLoading,
        child: profileAsync.when(
          loading: () => const ProfileSkeleton(),
          error: (e, _) => Center(
          child: Text(
            context.l10n.profileError(e),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              color: AppColors.error,
            ),
          ),
        ),  
        data: (profile) {
          // El único fallback que queda aquí es el localizado: el resto de la
          // precedencia nube/local ya la resolvió `profileViewProvider`.
          final displayName = profile.displayName.trim().isNotEmpty
              ? profile.displayName
              : context.l10n.profileDefaultName;
          final avatarId = profile.avatarId;
          final coins = profile.coins;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                const SizedBox(height: 16),
                // Cabecera: avatar en caja brutalista + nombre.
                Center(
                  child: Column(
                    children: [
                      NeoBox(
                  color: const Color.fromARGB(255, 27, 26, 25),
                  offset: 6,
                  padding: const EdgeInsets.all(24),
                  width: double.infinity,
                  child: Column(
                    children: [

                      Text(
                        context.l10n.profileTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      
                  
                    ],
                  ),
                  
                ),
                      const SizedBox(height: 16),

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
                      const SizedBox(height: 12),
                      _CoinsBadge(coins: coins),
                      // const SizedBox(height: 12),
                      // const WatchAdCoinsButton(),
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
                        profile.isConnected
                            ? context.l10n.profileConnectedAccount
                            : context.l10n.profileGuestAccount,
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
                  title: context.l10n.settingsTitle,
                  subtitle: context.l10n.profileSettingsSubtitle,
                  icon: Icons.settings,
                  accent: AppColors.primaryContainer,
                  onTap: () => context.push('/profile/settings'),
                ),
                const SizedBox(height: 16),
                ProfileCard(
                  title: context.l10n.profileChangeIcon,
                  subtitle: context.l10n.profileChooseAvatar,
                  icon: Icons.face_retouching_natural,
                  accent: AppColors.secondary,
                  onTap: () => context.push('/profile/avatar'),
                ),
                const SizedBox(height: 16),
                ProfileCard(
                  title: context.l10n.globalStatsTitle,
                  subtitle: context.l10n.profileGlobalStatsSubtitle,
                  icon: Icons.bar_chart,
                  accent: AppColors.tertiary,
                  onTap: () => context.push('/profile/stats'),
                ),
                const SizedBox(height: 16),

                ProfileCard(
                  title: context.l10n.profileFeedback,
                  subtitle: context.l10n.profileFeedbackSubtitle,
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
      ),
    );
  }

}

/// Badge con el saldo de monedas del usuario, debajo del avatar.
class _CoinsBadge extends StatelessWidget {
  const _CoinsBadge({required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.tertiary, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.monetization_on,
            size: 18,
            color: AppColors.tertiary,
          ),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
