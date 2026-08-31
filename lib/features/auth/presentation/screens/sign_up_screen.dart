import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/features/auth/presentation/widgets/login_form_pieces.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/providers.dart';
import '../../../../core/widgets/app_error_dialog.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_form_controllers.dart';
import '../../domain/inputs/auth_inputs.dart';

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

  /// Revalida la coincidencia de contraseñas en cada pulsación. La regla vive
  /// en `ConfirmPassword`; aquí solo se notifica el cambio.
  void _onConfirmChanged(String value) => ref
      .read(signUpFormControllerProvider.notifier)
      .onConfirmPasswordChanged(value);

  /// Valida y registra en `SignUpFormController`. Aquí solo se traduce el
  /// código de error devuelto a su diálogo localizado.
  Future<void> _submit() async {
    final error = await ref.read(signUpFormControllerProvider.notifier).signUp(
          displayName: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
          confirmPassword: _confirmCtrl.text,
        );

    if (error == null || !mounted) return;

    final l10n = context.l10n;
    final (String title, String message) = switch (error) {
      SignUpFormError.emptyName => (
          l10n.authSignUpMissingDataTitle,
          l10n.authSignUpMissingNameMessage,
        ),
      SignUpFormError.emptyEmail || SignUpFormError.invalidEmail => (
          l10n.authSignUpMissingDataTitle,
          l10n.authSignUpMissingEmailMessage,
        ),
      SignUpFormError.weakPassword => (
          l10n.authSignUpWeakPasswordTitle,
          l10n.authSignUpWeakPasswordMessage,
        ),
      SignUpFormError.emptyConfirm => (
          l10n.authSignUpMissingDataTitle,
          l10n.authSignUpEmptyConfirmMessage,
        ),
      SignUpFormError.mismatch => (
          l10n.authSignUpMismatchTitle,
          l10n.authSignUpMismatchMessage,
        ),
    };

    await showAppErrorDialog(context, message: message, title: title);
  }

  void _showAuthError(String code) {
    if (!mounted) return;
    final l10n = context.l10n;
    showAppErrorDialog(
      context,
      message: authErrorMessage(l10n, code),
      title: l10n.authSignUpErrorTitle,
    );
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
                    context.l10n.authSignUpTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.authSignUpSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white54,
                        ),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    context.l10n.authSignUpNameLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: context.l10n.authSignUpNameHint,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.authSignUpEmailLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: context.l10n.authSignUpEmailHint,
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.authSignUpPasswordLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: context.l10n.authSignUpPasswordHint,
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
                    onChanged: (value) => ref
                        .read(signUpFormControllerProvider.notifier)
                        .onPasswordChanged(value),
                    onSubmitted: (_) {
                      if (!loading) _submit();
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.authSignUpConfirmLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _confirmCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: context.l10n.authSignUpConfirmHint,
                      prefixIcon: const Icon(Icons.lock_reset_outlined),
                      errorText: ref
                                  .watch(signUpFormControllerProvider)
                                  .confirmPassword
                                  .displayError ==
                              ConfirmPasswordError.mismatch
                          ? context.l10n.authSignUpMismatchInlineError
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
                    label: Text(context.l10n.authSignUpSubmitButton),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            context.go('/login');
                          },
                    child: Text(context.l10n.authSignUpLoginLink),
                  ),
                  const LoginTermsFooter()
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
