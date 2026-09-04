import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_hero_text.dart';

/// Piezas de UI reutilizadas por [LoginScreen] (login_screen.dart): logo +
/// título, indicador de carga, campo con label, divisor decorativo, enlace
/// con ícono y footer de Términos y Condiciones. Extraídas para no superar
/// el límite de 250 líneas por widget del proyecto.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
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
              'assets/typefast.webp',
              color: AppColors.primaryContainer,
              width: 50,
              height: 50,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 24),
        NeoHeroText(
          context.l10n.authLoginBrandTitle,
          fontSize: width < 380 ? 34 : 42,
          color: AppColors.primaryContainer,
          shadow: 4,
        ),
      ],
    );
  }
}

/// Indicador de petición en curso (email, Google o invitado): guía al
/// usuario mientras espera.
class LoginLoadingIndicator extends StatelessWidget {
  const LoginLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.primaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          context.l10n.authLoginAuthenticating,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Enlace "¿Olvidaste tu contraseña?" alineado a la derecha, debajo del
/// campo de contraseña.
class LoginForgotPasswordLink extends StatelessWidget {
  const LoginForgotPasswordLink({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: InkWell(
        onTap: onTap,
        child: Text(
          context.l10n.authLoginForgotPasswordLink,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Enlace a la página de Términos y Condiciones (Firebase Hosting, ver
/// [LegalLinks]). Solo informativo: no bloquea el login ni requiere
/// aceptación explícita.
class LoginTermsFooter extends StatelessWidget {
  const LoginTermsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          context.l10n.authLoginTermsPrefix,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        _LegalLink(
          label: context.l10n.authLoginTermsLinkLabel,
          onTap: () => context.push('/terms'),
        ),
        Text(
          context.l10n.authLoginTermsAndLabel,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        _LegalLink(
          label: context.l10n.authLoginPrivacyLinkLabel,
          onTap: () => context.push('/privacy'),
        ),
      ],
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryContainer,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
class LoginFormField extends StatelessWidget {
  const LoginFormField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
}

class LoginDivider extends StatelessWidget {
  const LoginDivider({super.key});

  @override
  Widget build(BuildContext context) {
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
}

class LoginLink extends StatelessWidget {
  const LoginLink({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
            Icon(
              icon,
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
