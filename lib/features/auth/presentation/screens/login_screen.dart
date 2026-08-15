import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../application/auth_controller.dart';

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
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _signIn() {
    ref
        .read(authControllerProvider.notifier)
        .signInWithEmail(_emailCtrl.text, _passCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final loading = authState.status == AuthStatus.loading;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: NeoBackground(
        mode: NeoBgMode.grid,
        spacing: 32,
        color: AppColors.surfaceVariant,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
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
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeader(width),
                            const SizedBox(height: 48),
                            if (authState.status == AuthStatus.error) ...[
                              Text(
                                authState.error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                            _buildField(
                              label: 'Email',
                              child: TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  
                                  hintText: 'player@domain.com',
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildField(
                              label: 'Password',
                              child: TextField(
                                controller: _passCtrl,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  hintText: '••••••••',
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
                            const SizedBox(height: 24),
                            NeoButton(
                              fontSize: 16,
                              label: 'Entrar',
                              icon: Icons.login,
                              expand: true,
                              onPressed: loading ? null : _signIn,
                            ),
                            const SizedBox(height: 24),
                            _buildDivider(),
                            const SizedBox(height: 24),
                            NeoButton(
                              fontSize: 12,
                              label: 'Continuar con Google',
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
                                  'assets/google_icon/google_ico.png',
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            _buildLink(
                              icon: Icons.sports_esports,
                              label: 'Jugar como invitado',
                              onTap: loading
                                  ? null
                                  : () => ref
                                        .read(authControllerProvider.notifier)
                                        .signInAsGuest(),
                            ),
                            const SizedBox(height: 12),
                            _buildLink(
                              icon: Icons.person_add_alt,
                              label: 'Crear cuenta',
                              onTap: loading
                                  ? null
                                  : () => context.go('/signup'),
                            ),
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
      ),
    );
  }

  Widget _buildHeader(double width) {
    return Column(
      children: [
        Transform.rotate(
          angle: -0.05,
          child: NeoBox(
            width: 96,
            color: AppColors.background,
            offset: 4,
            alignment: Alignment.center,
            child: Image.asset(
              color: AppColors.primaryContainer,
                            'assets/typefast.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
          ),
        ),
        const SizedBox(height: 24),
        NeoHeroText(
          'TYPE FAST',
          fontSize: width < 380 ? 34 : 42,
          color: AppColors.primaryContainer,
          shadow: 4,
        ),
      ],
    );
  }

  Widget _buildField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 4,
            child: ColoredBox(color: AppColors.stroke),
          ),
        ),
        SizedBox(width: 12),
        SizedBox(
          width: 16,
          height: 16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              border: Border.all(color: AppColors.stroke, width: 2),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 4,
            child: ColoredBox(color: AppColors.stroke),
          ),
        ),
      ],
    );
  }

  Widget _buildLink({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 4),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.stroke, width: 4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.sports_esports,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
