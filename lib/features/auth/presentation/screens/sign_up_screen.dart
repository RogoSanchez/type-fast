import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/widgets/app_error_dialog.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../application/auth_controller.dart';

/// Pantalla de creación de cuenta: nombre de usuario, correo y contraseña
/// (repetida para confirmarla).
///
/// Separada de [LoginScreen]. Cada campo lleva un `Text` como etiqueta
/// encima del `TextField` (no `labelText` ni `value`) y un `hintText` con
/// un ejemplo para guiar al usuario.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  /// `true` si el usuario ya escribió en el campo de confirmación y las
  /// contraseñas no coinciden; se muestra como error bajo el campo.
  bool _confirmMismatch = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<UserProfile?>>(currentUserProvider,
        (prev, next) {
      if (!mounted) return;
      if (next.value != null) context.go('/');
    });
    // Los errores del backend (p. ej. email ya en uso) se muestran con el
    // dialog reutilizable en lugar de un texto inline.
    ref.listenManual<AuthState>(authControllerProvider, (prev, next) {
      if (!mounted) return;
      if (next.status == AuthStatus.error && next.error != null) {
        _showAuthError(next.error!);
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  /// Revalida la coincidencia de contraseñas en cada pulsación.
  void _onConfirmChanged(String _) {
    final mismatch =
        _confirmCtrl.text.isNotEmpty && _confirmCtrl.text != _passCtrl.text;
    if (mismatch != _confirmMismatch) {
      setState(() => _confirmMismatch = mismatch);
    }
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (name.isEmpty) {
      await showAppErrorDialog(
        context,
        message: 'Escribe un nombre de usuario.',
        title: 'Faltan datos',
      );
      return;
    }
    if (email.isEmpty) {
      await showAppErrorDialog(
        context,
        message: 'Escribe tu correo.',
        title: 'Faltan datos',
      );
      return;
    }
    if (password.length < 6) {
      await showAppErrorDialog(
        context,
        message: 'La contraseña debe tener al menos 6 caracteres.',
        title: 'Contraseña débil',
      );
      return;
    }
    if (confirm.isEmpty) {
      await showAppErrorDialog(
        context,
        message: 'Repite la contraseña para confirmarla.',
        title: 'Faltan datos',
      );
      return;
    }
    if (password != confirm) {
      setState(() => _confirmMismatch = true);
      await showAppErrorDialog(
        context,
        message: 'Las contraseñas no coinciden. Revísalas e inténtalo de nuevo.',
        title: 'Contraseñas distintas',
      );
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .signUpWithEmail(email, password, name);
  }

  void _showAuthError(String message) {
    if (!mounted) return;
    showAppErrorDialog(context, message: message, title: 'Error');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final loading = authState.status == AuthStatus.loading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // const Icon(Icons.person_add_alt,
                  //     size: 72, color: Color(0xFF00E5FF)),
                  const SizedBox(height: 16),
                  Text(
                    'CREAR CUENTA',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Elige un nombre de usuario y empieza a competir.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white54,
                        ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Nombre de usuario',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Nombre o apodo favorito',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Correo',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'usuario@correo.com',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Contraseña',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: 'mínimo 6 caracteres',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) {
                      if (!loading) _submit();
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Repetir contraseña',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _confirmCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: 'repite tu contraseña',
                      prefixIcon: const Icon(Icons.lock_reset_outlined),
                      errorText: _confirmMismatch
                          ? 'Las contraseñas no coinciden'
                          : null,
                      errorStyle: const TextStyle(color: Color(0xFFFF5E5B)),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onChanged: _onConfirmChanged,
                    onSubmitted: (_) {
                      if (!loading) _submit();
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: loading ? null : _submit,
                    icon: const Icon(Icons.person_add_alt),
                    label: const Text('Crear cuenta'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            context.go('/login');
                          },
                    child: const Text('¿Ya tienes cuenta? Entra'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
