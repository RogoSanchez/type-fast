import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/watch_ad_coins_button.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/domain/avatar_purchase_exception.dart';
import '../../application/profile_controller.dart';
import '../../domain/avatar_options.dart';
import '../widgets/avatar_purchase_dialog.dart';
import '../widgets/avatar_tile.dart';

/// Grid de avatares predefinidos, agrupado por categoría (una tab por
/// [AvatarCategory]).
///
/// Con cuenta conectada el avatar (y su compra) se guarda en la nube
/// (`AuthController.updateAvatarId` / `AuthRepository.unlockAvatar` ->
/// `users/{uid}`); para invitados (sin nube) se persiste en Hive. Un avatar
/// con `price > 0` no seleccionado antes pide confirmación y descuenta
/// monedas (`ProfileController.purchaseAvatar`) antes de seleccionarlo. Se
/// notifica con un snackbar y se vuelve a la pantalla anterior.
class AvatarPickerScreen extends ConsumerWidget {
  const AvatarPickerScreen({super.key});

  String _categoryLabel(BuildContext context, AvatarCategory category) {
    switch (category) {
      case AvatarCategory.robots:
        return context.l10n.avatarCategoryRobots;
      case AvatarCategory.criaturas:
        return context.l10n.avatarCategoryCriaturas;
      case AvatarCategory.pixel:
        return context.l10n.avatarCategoryPixel;
      case AvatarCategory.emojis:
        return context.l10n.avatarCategoryEmojis;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileViewProvider);
    final accent = const Color(0xFF00E5FF);

    return DefaultTabController(
      length: AvatarCategory.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.profileChangeIcon),
          bottom: TabBar(
            isScrollable: true,
            labelColor: accent,
            unselectedLabelColor: AppColors.onSurfaceVariant,
            indicatorColor: accent,
            tabs: [
              for (final category in AvatarCategory.values)
                Tab(text: _categoryLabel(context, category)),
            ],
          ),
        ),
        body: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              Center(child: Text(context.l10n.avatarPickerError(e))),
          data: (profile) {
            final currentAvatarId = profile.avatarId;

            Future<void> selectAndClose(String id) async {
              await ref.read(profileControllerProvider).selectAvatar(id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.avatarPickerUpdated)),
              );
              context.pop();
            }

            Future<void> purchaseAndSelect(AvatarOption option) async {
              final confirmed = await showAvatarPurchaseDialog(
                context,
                option: option,
                coins: profile.coins,
              );
              if (!confirmed || !context.mounted) return;

              try {
                await ref
                    .read(profileControllerProvider)
                    .purchaseAvatar(option);
              } on InsufficientCoinsException {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text(context.l10n.avatarPurchaseInsufficientCoins),
                  ),
                );
                return;
              } on AvatarAlreadyOwnedException {
                // Ya se compró desde otra sesión: seguir para seleccionarlo.
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.avatarPurchaseError)),
                );
                return;
              }

              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.avatarPurchaseSuccess)),
              );
              await selectAndClose(option.id);
            }

            Future<void> onSelect(AvatarOption option) {
              return profile.isAvatarUnlocked(option.id)
                  ? selectAndClose(option.id)
                  : purchaseAndSelect(option);
            }

            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: WatchAdCoinsButton(expand: true),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final category in AvatarCategory.values)
                        _AvatarCategoryGrid(
                          options: avatarOptionsFor(category),
                          currentAvatarId: currentAvatarId,
                          isUnlocked: profile.isAvatarUnlocked,
                          accent: accent,
                          onSelect: onSelect,
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AvatarCategoryGrid extends StatelessWidget {
  const _AvatarCategoryGrid({
    required this.options,
    required this.currentAvatarId,
    required this.isUnlocked,
    required this.accent,
    required this.onSelect,
  });

  final List<AvatarOption> options;
  final String currentAvatarId;
  final bool Function(String id) isUnlocked;
  final Color accent;
  final Future<void> Function(AvatarOption option) onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: options.length,
      itemBuilder: (context, i) {
        final option = options[i];
        final selected = option.id == currentAvatarId;
        return AvatarTile(
          option: option,
          selected: selected,
          unlocked: isUnlocked(option.id),
          accent: accent,
          onTap: () => onSelect(option),
        );
      },
    );
  }
}
