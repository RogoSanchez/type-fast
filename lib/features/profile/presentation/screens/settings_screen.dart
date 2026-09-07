import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/widgets/app_error_dialog.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/profile_controller.dart';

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.settingsNameUpdated)),
      );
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

  /// Fila del selector de idioma: bandera, nombre y marca de selección.
  Widget _languageTile(
    BuildContext context,
    String code, {
    required String flagAsset,
    required String label,
    required String activeCode,
  }) {
    final selected = activeCode == code;
    return ListTile(
      onTap: () =>
          ref.read(localeControllerProvider.notifier).setLanguage(code),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset(
          flagAsset,
          width: 30,
          height: 21,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        label,
        style: TextStyle(color: selected ? const Color(0xFF4ADE80) : null),
      ),
      selected: selected,
      trailing:
          selected ? const Icon(Icons.check, color: Color(0xFF4ADE80)) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileViewProvider);

    // Idioma efectivamente activo (resuelto por la app: dispositivo o elección).
    final activeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: LoadingOverlay(
        loading: _saving,
        child: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.l10n.settingsError(e))),
        data: (profile) {
          // Copia el nombre al campo solo la primera vez, para no pisar lo que
          // el usuario esté escribiendo ante refrescos del provider. Se hace
          // AQUÍ y no con `ref.listen`, que no se dispara con el valor actual
          // sino solo ante cambios posteriores.
          _seedName(profile);
          final canSave = _nameCtrl.text.trim().isNotEmpty;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                context.l10n.settingsDisplayName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                maxLength: 24,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (canSave) _saveName();
                },
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: canSave ? _saveName : null,
                icon: const Icon(Icons.save_outlined),
                label: Text(context.l10n.settingsSaveName),
              ),
              const SizedBox(height: 32),
              Text(
                context.l10n.settingsSound,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                color: const Color(0xFF151A24),
                shape: RoundedRectangleBorder(
                ),
                child: SwitchListTile(
                  value: profile.soundEnabled,
                  onChanged: (enabled) =>
                      ref.read(profileControllerProvider).setSoundEnabled(enabled),
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: Text(context.l10n.settingsSoundEffects),
                  subtitle: Text(
                    context.l10n.settingsSoundEffectsSubtitle,
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                context.l10n.settingsLanguage,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                color: const Color(0xFF151A24),
                shape: RoundedRectangleBorder(
                ),
                child: Column(
                  children: [
                    _languageTile(
                      context,
                      'en',
                      flagAsset: 'assets/flags/USA.webp',
                      label: context.l10n.settingsLanguageEnglish,
                      activeCode: activeCode,
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    _languageTile(
                      context,
                      'es',
                      flagAsset: 'assets/flags/SPAIN.webp',
                      label: context.l10n.settingsLanguageSpanish,
                      activeCode: activeCode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                context.l10n.settingsSession,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout),
                label: Text(context.l10n.settingsSignOut),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF5E5B),
                  side: const BorderSide(color: Color(0xFFFF5E5B)),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _saving ? null : _deleteAccount,
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(context.l10n.settingsDeleteAccount),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF5E5B),
                  side: const BorderSide(color: Color(0xFFFF5E5B)),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                context.l10n.settingsHelp,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
            
              const SizedBox(height: 16),
              Text(
                context.l10n.settingsLocalDataNotice,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.white38),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}
