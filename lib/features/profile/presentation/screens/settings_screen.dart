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

  /// Siembra el campo de nombre UNA sola vez, en cuanto ya conocemos tanto el
  /// perfil de auth como las prefs locales. Se llama desde `build`, que se
  /// re-ejecuta al resolverse cualquiera de los dos providers. Sin esto, el
  /// campo quedaba vacío (sobre todo para cuentas conectadas).
  void _seedName() {
    if (_initialized) return;
    final u = ref.read(currentUserProvider).value;
    final p = ref.read(userPrefsProvider).valueOrNull;
    if (u == null || p == null) return; // aún no están ambas fuentes listas

    _initialized = true;
    if (!u.isGuest) {
      // Conectada → nube primero; fallback a la local si la nube está vacía.
      _nameCtrl.text =
          u.displayName.trim().isNotEmpty ? u.displayName : p.displayName;
    } else {
      // Invitada → local primero; fallback al nombre anónimo.
      _nameCtrl.text =
          p.displayName.trim().isNotEmpty ? p.displayName : u.displayName;
    }
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final prefsAsync = ref.watch(userPrefsProvider);
    // Se observa el stream de auth para que `_seedName` pueda ejecutarse en
    // cuanto el usuario conectado esté disponible (y el build se re-ejecute).
    ref.watch(currentUserProvider);

    // Copia el nombre al campo solo la primera vez, para no pisar lo que el
    // usuario esté escribiendo ante refrescos del provider. La fuente es la
    // nube para cuentas conectadas y Hive para invitados.
    //
    // La siembra se hace AQUÍ en build (no con `ref.listen`, que NO se dispara
    // con el valor actual sino solo ante cambios posteriores). Como ambos
    // providers ya están resueltos al entrar, el build es el único punto que se
    // garantiza ejecutar; `_initialized` evita re-sembrar tras editar.
    _seedName();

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
