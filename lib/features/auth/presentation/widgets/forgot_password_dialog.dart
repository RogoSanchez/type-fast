import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:type_fast/core/network/network_diagnostics.dart';
import 'package:type_fast/l10n/app_localizations.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_form_controllers.dart';

/// Abre [ForgotPasswordDialog] sobre el login.
Future<void> showForgotPasswordDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const ForgotPasswordDialog(),
  );
}

/// Dialog para recuperar contraseña: pide el email y dispara el correo de
/// reseteo de Firebase Auth ([AuthController.sendPasswordResetEmail]).
///
/// No depende del `AuthState` global (a propósito, ver el comentario en
/// [AuthController.sendPasswordResetEmail]): maneja su propio estado de
/// carga/error/éxito, así no interfiere con el login que está detrás.
class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({super.key});

  @override
  ConsumerState<ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  final _emailCtrl = TextEditingController();
  bool _submitting = false;
  bool _sent = false;
  String? _errorText;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    setState(() {
      _submitting = true;
      _errorText = null;
    });

    final result = await ref
        .read(forgotPasswordFormControllerProvider.notifier)
        .submit(_emailCtrl.text);

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errorText = switch (result.validationError) {
        ForgotPasswordFormError.emptyEmail =>
          l10n.authForgotPasswordEmptyEmailMessage,
        ForgotPasswordFormError.invalidEmail =>
          l10n.authForgotPasswordInvalidEmailMessage,
        null => result.backendErrorCode == null
            ? null
            : authErrorMessage(l10n, result.backendErrorCode!),
      };
      _sent = result.validationError == null && result.backendErrorCode == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.stroke, width: 4),
      ),
      title: Text(
        _sent
            ? l10n.authForgotPasswordSuccessTitle
            : l10n.authForgotPasswordTitle,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.onSurface,
        ),
      ),
      content: _sent ? _buildSuccess(l10n) : _buildForm(l10n),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        if (_sent)
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.onPrimaryContainer,
              shape: const RoundedRectangleBorder(
                side: BorderSide(color: AppColors.stroke, width: 4),
              ),
            ),
            child: Text(l10n.dialogClose),
          )
        else
          FilledButton.tonal(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.onPrimaryContainer,
              shape: const RoundedRectangleBorder(
                side: BorderSide(color: AppColors.stroke, width: 4),
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l10n.authForgotPasswordSubmitButton),
          ),
      ],
    );
  }

  Widget _buildSuccess(AppLocalizations l10n) {
    return Text(
      l10n.authForgotPasswordSuccessMessage,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurfaceVariant,
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.authForgotPasswordSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitting ? null : _submit(),
          decoration: InputDecoration(
            hintText: l10n.authForgotPasswordEmailHint,
            errorText: _errorText,
          ),
        ),
      ],
    );
  }
}
