import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_error_dialog.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/profile_controller.dart';
import '../widgets/settings_account_card.dart';
import '../widgets/settings_info_footer.dart';
import '../widgets/settings_language_card.dart';
import '../widgets/settings_profile_card.dart';
import '../widgets/settings_section_header.dart';
import '../widgets/settings_sound_card.dart';

/// Ajustes generales del perfil: nombre visible, sonido y sesión.
///
/// - **Cuenta conectada** (email/Google): el nombre de usuario se guarda en
///   la nube (perfil de Firebase + `users/{uid}`) vía `AuthController`.
/// - **Invitado**: no tiene nube, así que el nombre cae en Hive
///   (`UserPrefsRepository`) como dato local.
/// - El **sonido** es una preferencia local y siempre vive en Hive.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);
    try {
      await ref.read(profileControllerProvider).saveDisplayName(name);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.settingsNameUpdated)));
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        title: context.l10n.settingsTitle,
        message: context.l10n.errorNoConnection,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Siembra el campo de nombre UNA sola vez, en cuanto el perfil resuelto ya
  /// incluye al usuario. La precedencia nube/local la decide
  /// `profileViewProvider`; aquí solo se copia al `TextEditingController`,
  /// que es estado propio del widget.
  void _seedName(ProfileView profile) {
    if (_initialized || !profile.userResolved) return;
    _initialized = true;
    _nameCtrl.text = profile.displayName;
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) context.go('/login');
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.l10n.settingsDeleteAccount),
        content: Text(context.l10n.settingsDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.l10n.settingsDeleteAccount),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      if (mounted) context.go('/login');
    } catch (_) {
      if (!mounted) return;
      await showAppErrorDialog(
        context,
        title: context.l10n.settingsDeleteAccount,
        message: context.l10n.settingsDeleteNeedsLogin,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileViewProvider);

    // Idioma efectivamente activo (resuelto por la app: dispositivo o elección).
    final activeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: LoadingOverlay(
        loading: _saving,
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryContainer,
            ),
          ),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.l10n.settingsError(e),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  color: AppColors.error,
                ),
              ),
            ),
          ),
          data: (profile) {
            // Copia el nombre al campo solo la primera vez, para no pisar lo que
            // el usuario esté escribiendo ante refrescos del provider. Se hace
            // AQUÍ y no con `ref.listen`, que no se dispara con el valor actual
            // sino solo ante cambios posteriores.
            _seedName(profile);
            final canSave = _nameCtrl.text.trim().isNotEmpty;
            return SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      SettingsSectionHeader(
                        title: context.l10n.settingsDisplayName,
                        icon: Icons.badge_outlined,
                      ),
                      const SizedBox(height: 8),
                      SettingsProfileCard(
                        controller: _nameCtrl,
                        canSave: canSave,
                        saveLabel: context.l10n.settingsSaveName,
                        onChanged: (_) => setState(() {}),
                        onSave: _saveName,
                      ),
                      const SizedBox(height: 24),
                      SettingsSectionHeader(
                        title: context.l10n.settingsSound,
                        icon: Icons.volume_up_outlined,
                      ),
                      const SizedBox(height: 8),
                      SettingsSoundCard(
                        value: profile.soundEnabled,
                        title: context.l10n.settingsSoundEffects,
                        subtitle: context.l10n.settingsSoundEffectsSubtitle,
                        onChanged: (enabled) => ref
                            .read(profileControllerProvider)
                            .setSoundEnabled(enabled),
                      ),
                      const SizedBox(height: 24),
                      SettingsSectionHeader(
                        title: context.l10n.settingsLanguage,
                        icon: Icons.language_outlined,
                      ),
                      const SizedBox(height: 8),
                      SettingsLanguageCard(
                        activeCode: activeCode,
                        englishLabel: context.l10n.settingsLanguageEnglish,
                        spanishLabel: context.l10n.settingsLanguageSpanish,
                        onSelect: (code) => ref
                            .read(localeControllerProvider.notifier)
                            .setLanguage(code),
                      ),
                      const SizedBox(height: 24),
                      SettingsSectionHeader(
                        title: context.l10n.settingsSession,
                        icon: Icons.shield_outlined,
                        accent: AppColors.secondary,
                      ),
                      const SizedBox(height: 8),
                      SettingsAccountCard(
                        signOutLabel: context.l10n.settingsSignOut,
                        deleteLabel: context.l10n.settingsDeleteAccount,
                        deleteEnabled: !_saving,
                        onSignOut: _signOut,
                        onDelete: _deleteAccount,
                      ),
                      const SizedBox(height: 24),
                      SettingsSectionHeader(
                        title: context.l10n.settingsHelp,
                        icon: Icons.info_outline,
                      ),
                      const SizedBox(height: 8),
                      SettingsInfoFooter(
                        notice: context.l10n.settingsLocalDataNotice,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
