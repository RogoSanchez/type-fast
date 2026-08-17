import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/application/auth_controller.dart';
import '../../domain/avatar_options.dart';
import '../widgets/avatar_tile.dart';

/// Grid de avatares predefinidos.
///
/// Con cuenta conectada el avatar se guarda en la nube
/// (`AuthController.updateAvatarId` -> `users/{uid}/avatarId`); para
/// invitados (sin nube) se persiste en Hive. Se notifica con un snackbar y
/// se vuelve a la pantalla anterior.
class AvatarPickerScreen extends ConsumerWidget {
  const AvatarPickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(userPrefsProvider);
    final user = ref.watch(currentUserProvider).value;
    final isConnected = user != null && !user.isGuest;
    final accent = const Color(0xFF00E5FF);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileChangeIcon)),
      body: prefsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.l10n.avatarPickerError(e))),
        data: (prefs) {
          // La selección actual viene de la nube si hay cuenta conectada.
          final currentAvatarId =
              isConnected ? user.avatarId : prefs.avatarId;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemCount: avatarOptions.length,
            itemBuilder: (context, i) {
              final option = avatarOptions[i];
              final selected = option.id == currentAvatarId;
              return AvatarTile(
                option: option,
                selected: selected,
                accent: accent,
                onTap: () async {
                  if (isConnected) {
                    // Dato de usuario → nube.
                    await ref
                        .read(authControllerProvider.notifier)
                        .updateAvatarId(option.id);
                  } else {
                    // Invitado → local.
                    await ref
                        .read(userPrefsRepositoryProvider)
                        .setAvatarId(option.id);
                    ref.invalidate(userPrefsProvider);
                  }
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.avatarPickerUpdated)),
                  );
                  context.pop();
                },
              );
            },
          );
        },
      ),
    );
  }
}
