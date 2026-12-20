import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/core/network/network_diagnostics.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_error_dialog.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_form_controllers.dart';
import '../../domain/inputs/auth_inputs.dart';
import '../widgets/login_form_pieces.dart';

/// Pantalla de creación de cuenta con el mismo diseño de carta neobrutalista
/// que [LoginScreen]: bloque `surface-container` con borde negro de 4px y
/// sombra dura de 8px, barra de acento cian superior y logo rotado.
///
/// Pide nombre de usuario, correo y contraseña (repetida para confirmarla).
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

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<UserProfile?>>(currentUserProvider,
        (prev, next) {
      if (!mounted) return;
      if (next.value != null) context.go('/');
    });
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

  void _onConfirmChanged(String value) => ref
      .read(signUpFormControllerProvider.notifier)
      .onConfirmPasswordChanged(value);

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
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: NeoBox(
                color: AppColors.surfaceContainer,
                offset: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.stroke,
                            width: 4,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LoginHeader(width: width,title: context.l10n.authSignUpTitle),
                          const SizedBox(height: 48),
                          if (loading) ...[
                            const LoginLoadingIndicator(),
                            const SizedBox(height: 20),
                          ],
                          LoginFormField(
                            label: context.l10n.authSignUpNameLabel,
                            child: TextField(
                              controller: _nameCtrl,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: context.l10n.authSignUpNameHint,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          LoginFormField(
                            label: context.l10n.authSignUpEmailLabel,
                            child: TextField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: context.l10n.authSignUpEmailHint,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          LoginFormField(
                            label: context.l10n.authSignUpPasswordLabel,
                            child: TextField(
                              controller: _passCtrl,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: context.l10n.authSignUpPasswordHint,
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
                            ),
                          ),
                          const SizedBox(height: 12),
                          LoginFormField(
                            label: context.l10n.authSignUpConfirmLabel,
                            child: TextField(
                              controller: _confirmCtrl,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                hintText: context.l10n.authSignUpConfirmHint,
                                errorText: ref
                                            .watch(
                                              signUpFormControllerProvider,
                                            )
                                            .confirmPassword
                                            .displayError ==
                                        ConfirmPasswordError.mismatch
                                    ? context.l10n.authSignUpMismatchInlineError
                                    : null,
                                errorStyle: const TextStyle(
                                  color: Color(0xFFFF5E5B),
                                ),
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
                          ),
                          const SizedBox(height: 16),
                          NeoButton(
                            fontSize: 13,
                            label: context.l10n.authSignUpSubmitButton,
                            icon: Icons.person_add_alt,
                            expand: true,
                            onPressed: loading ? null : _submit,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: loading
                                ? null
                                : () => context.go('/login'),
                            child: Text(context.l10n.authSignUpLoginLink),
                          ),
                          const SizedBox(height: 24),
                          const LoginTermsFooter(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}