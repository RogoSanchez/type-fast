import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_error_dialog.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/watch_ad_coins_button.dart';
import '../../../../l10n/l10n.dart';
import '../../../../core/errors/avatar_purchase_exception.dart';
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
class AvatarPickerScreen extends ConsumerStatefulWidget {
  const AvatarPickerScreen({super.key});

  @override
  ConsumerState<AvatarPickerScreen> createState() =>
      _AvatarPickerScreenState();
}

class _AvatarPickerScreenState extends ConsumerState<AvatarPickerScreen> {
  bool _saving = false;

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

  Future<void> selectAndClose(String id) async {
    setState(() => _saving = true);
    try {
      await ref.read(profileControllerProvider).selectAvatar(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.avatarPickerUpdated)),
      );
      context.pop();
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        title: context.l10n.profileChangeIcon,
        message: context.l10n.errorNoConnection,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> purchaseAndSelect(AvatarOption option, int coins) async {
    final confirmed = await showAvatarPurchaseDialog(
      context,
      option: option,
      coins: coins,
    );
    if (!confirmed || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref.read(profileControllerProvider).purchaseAvatar(option);
    } on InsufficientCoinsException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.avatarPurchaseInsufficientCoins)),
      );
      setState(() => _saving = false);
      return;
    } on AvatarAlreadyOwnedException {
      // Ya se compró desde otra sesión: seguir para seleccionarlo.
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      await showAppErrorDialog(
        context,
        title: context.l10n.profileChangeIcon,
        message: context.l10n.errorNoConnection,
      );
      return;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.avatarPurchaseSuccess)),
    );
    await selectAndClose(option.id);
  }

  @override
  Widget build(BuildContext context) {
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
        body: LoadingOverlay(
          loading: _saving,
          child: profileAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(context.l10n.avatarPickerError(e))),
            data: (profile) {
              final currentAvatarId = profile.avatarId;

              Future<void> onSelect(AvatarOption option) {
                return profile.isAvatarUnlocked(option.id)
                    ? selectAndClose(option.id)
                    : purchaseAndSelect(option, profile.coins);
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
