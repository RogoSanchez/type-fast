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
import '../widgets/forgot_password_dialog.dart';
import '../widgets/login_form_pieces.dart';

/// Pantalla de inicio de sesión (fiel a `login/code.html`).
///
/// Bloque central `surface-container` con borde negro de 4px y sombra dura
/// de 8px, barra de acento cian superior, logo rotado y campos con relleno
/// `surface-bright`. La creación de cuenta vive en [SignUpScreen]
/// (`/signup`); aquí solo se entra con correo+contraseña, Google o invitado.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    // Cuando hay sesión activa, ir al home.
    ref.listenManual<AsyncValue<UserProfile?>>(currentUserProvider, (
      prev,
      next,
    ) {
      if (!mounted) return;
      if (next.value != null) context.go('/');
    });
    // Errores del backend (email/password incorrectos, red, etc.) se muestran
    // en un dialog intuitivo para que el usuario sepa qué falló.
    ref.listenManual<AuthState>(authControllerProvider, (prev, next) {
      if (!mounted) return;
      if (next.status == AuthStatus.error && next.error != null) {
        _showError(
          title: context.l10n.authLoginErrorTitle,
          message: authErrorMessage(context.l10n, next.error!),
        );
      }
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  /// Valida los campos ANTES de llamar a Firebase. Sin esto, los strings vacíos
/// llegan al plugin nativo y este lanza `IllegalArgumentException: Given
/// String is empty or null` (mensaje confuso para el usuario).
/// Valida y autentica en `LoginFormController`. Aquí solo se traduce el
/// código de error devuelto a su texto localizado.
Future<void> _signIn() async {
  final error = await ref
      .read(loginFormControllerProvider.notifier)
      .signIn(_emailCtrl.text, _passCtrl.text);

  if (error == null || !mounted) return;

  final l10n = context.l10n;
  await _showError(
    title: error == LoginFormError.invalidEmail
        ? l10n.authLoginInvalidEmailTitle
        : l10n.authLoginMissingDataTitle,
    message: switch (error) {
      LoginFormError.emptyEmail => l10n.authLoginEmptyEmailMessage,
      LoginFormError.invalidEmail => l10n.authLoginInvalidEmailMessage,
      LoginFormError.emptyPassword => l10n.authLoginEmptyPasswordMessage,
    },
  );
}

Future<void> _showError({required String title, required String message}) {
  return showAppErrorDialog(context, title: title, message: message);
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
                      // Barra de acento superior.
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
                            LoginHeader(width: width, title: context.l10n.authLoginTitle),
                            const SizedBox(height: 48),
                            if (authState.status == AuthStatus.loading) ...[
                              const LoginLoadingIndicator(),
                              const SizedBox(height: 20),
                            ],
                            // Los errores de validación y del backend se
                            // muestran en un dialog intuitivo (listenManual
                            // en initState), no inline.
                            LoginFormField(
                              label: context.l10n.authLoginEmailLabel,
                              child: TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  hintText: context.l10n.authLoginEmailHint,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            LoginFormField(
                              label: context.l10n.authLoginPasswordLabel,
                              child: TextField(
                                controller: _passCtrl,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  hintText: context.l10n.authLoginPasswordHint,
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
                                onSubmitted: (_) => _signIn(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            LoginForgotPasswordLink(
                              onTap: loading
                                  ? null
                                  : () => showForgotPasswordDialog(context),
                            ),
                            const SizedBox(height: 16),
                            NeoButton(
                              fontSize: 13,
                              label: context.l10n.authLoginButton,
                              icon: Icons.login,
                              expand: true,
                              onPressed: loading ? null : _signIn,
                            ),
                            const SizedBox(height: 24),
                            const LoginDivider(),
                            const SizedBox(height: 24),
                            NeoButton(
                              fontSize: 13,
                              label: context.l10n.authLoginGoogleButton,
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.onSurface,
                              icon: null,
                              onPressed: loading
                                  ? null
                                  : () => ref
                                        .read(authControllerProvider.notifier)
                                        .signInWithGoogle(),
                              leading: SizedBox(
                                height: 20,
                                width: 20,
                                child: Image.asset(
                                  'assets/google_icon/google_ico.webp',
                                ),
                              ),
                            ),
                            TextButton(
                    onPressed: loading
                        ? null
                        : () {
                            context.go('/signup');
                          },
                    child: Text(context.l10n.authLoginCreateAccountLink),),
                            const SizedBox(height: 12),

                            LoginLink(
                              icon: Icons.sports_esports,
                              label: context.l10n.authLoginGuestLink,
                              onTap: loading
                                  ? null
                                  : () => ref
                                        .read(authControllerProvider.notifier)
                                        .signInAsGuest(),
                            ),
                            const SizedBox(height: 12),
                            // Plan A + C: modo offline sin exige sesión.
                            LoginLink(
                              icon: Icons.wifi_tethering,
                              label: 'Jugar en red local (sin conexión)',
                              onTap: loading ? null : () => context.push('/offline'),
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
