import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../auth/application/auth_controller.dart';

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

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final user = ref.read(currentUserProvider).value;
    if (user != null && !user.isGuest) {
      // Cuenta conectada → el nombre es un dato de usuario: a la nube.
      await ref.read(authControllerProvider.notifier).updateDisplayName(name);
    } else {
      // Invitado → sin nube, se guarda localmente.
      await ref.read(userPrefsRepositoryProvider).setDisplayName(name);
      ref.invalidate(userPrefsProvider);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nombre actualizado')),
    );
  }

  Future<void> _setSoundEnabled(bool enabled) async {
    await ref.read(userPrefsRepositoryProvider).setSoundEnabled(enabled);
    ref.invalidate(userPrefsProvider);
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(userPrefsProvider);
    final user = ref.watch(currentUserProvider).value;
    final isConnected = user != null && !user.isGuest;

    // Copia el nombre al campo solo la primera vez, para no pisar lo que el
    // usuario esté escribiendo ante refrescos del provider. La fuente es la
    // nube para cuentas conectadas y Hive para invitados.
    ref.listen(userPrefsProvider, (prev, next) {
      if (next.hasValue && !_initialized) {
        _initialized = true;
        if (isConnected) {
          _nameCtrl.text = user.displayName;
        } else {
          _nameCtrl.text = next.value!.displayName;
        }
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes generales')),
      body: prefsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (prefs) {
          final canSave = _nameCtrl.text.trim().isNotEmpty;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Nombre visible',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                maxLength: 24,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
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
                label: const Text('Guardar nombre'),
              ),
              const SizedBox(height: 32),
              Text(
                'Sonido',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                color: const Color(0xFF151A24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  value: prefs.soundEnabled,
                  onChanged: _setSoundEnabled,
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Efectos de sonido'),
                  subtitle: const Text(
                    'Activa o desactiva los sonidos de la app.',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Sesión',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF5E5B),
                  side: const BorderSide(color: Color(0xFFFF5E5B)),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Ayuda',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
            
              const SizedBox(height: 16),
              Text(
                'Los datos del perfil se guardan localmente en este '
                'dispositivo.',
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
    );
  }
}
