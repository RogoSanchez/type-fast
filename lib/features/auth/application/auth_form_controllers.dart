import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:formz/formz.dart';

import '../domain/inputs/auth_inputs.dart';
import 'auth_controller.dart';

/// Error de validación a mostrar, en el orden en que lo veía el usuario.
///
/// Es un **código**, no un mensaje: la traducción a texto localizado la hace
/// la UI, que es la única con acceso a `AppLocalizations`.
enum LoginFormError { emptyEmail, invalidEmail, emptyPassword }

/// Estado del formulario de login.
@immutable
class LoginFormState {
  const LoginFormState({
    this.email = const Email.pure(),
    this.password = const LoginPassword.pure(),
  });

  final Email email;
  final LoginPassword password;

  bool get isValid => Formz.validate([email, password]);

  /// Primer error a reportar, respetando la precedencia original:
  /// email vacío → email inválido → password vacío.
  LoginFormError? get firstError => switch (email.displayError) {
        EmailError.empty => LoginFormError.emptyEmail,
        EmailError.invalid => LoginFormError.invalidEmail,
        null => password.displayError == null
            ? null
            : LoginFormError.emptyPassword,
      };

  LoginFormState copyWith({Email? email, LoginPassword? password}) =>
      LoginFormState(
        email: email ?? this.email,
        password: password ?? this.password,
      );
}

/// Valida el formulario de login y, si está correcto, autentica.
class LoginFormController extends StateNotifier<LoginFormState> {
  LoginFormController(this._ref) : super(const LoginFormState());

  final Ref _ref;

  void onEmailChanged(String value) =>
      state = state.copyWith(email: Email.dirty(value));

  void onPasswordChanged(String value) =>
      state = state.copyWith(password: LoginPassword.dirty(value));

  /// Valida y, si todo está bien, inicia sesión.
  ///
  /// Devuelve el error de validación a mostrar, o `null` si se procedió a
  /// autenticar (los errores de Firebase llegan por `authControllerProvider`).
  Future<LoginFormError?> signIn(String email, String password) async {
    final trimmedEmail = email.trim();
    state = LoginFormState(
      email: Email.dirty(trimmedEmail),
      password: LoginPassword.dirty(password),
    );

    final error = state.firstError;
    if (error != null) return error;

    await _ref
        .read(authControllerProvider.notifier)
        .signInWithEmail(trimmedEmail, password);
    return null;
  }
}

final loginFormControllerProvider =
    StateNotifierProvider.autoDispose<LoginFormController, LoginFormState>(
  (ref) => LoginFormController(ref),
);

/// Error de validación del registro, en el orden en que lo veía el usuario.
enum SignUpFormError {
  emptyName,
  emptyEmail,
  invalidEmail,
  weakPassword,
  emptyConfirm,
  mismatch,
}

/// Estado del formulario de registro.
@immutable
class SignUpFormState {
  const SignUpFormState({
    this.displayName = const DisplayName.pure(),
    this.email = const Email.pure(),
    this.password = const Password.pure(),
    this.confirmPassword = const ConfirmPassword.pure(),
  });

  final DisplayName displayName;
  final Email email;
  final Password password;
  final ConfirmPassword confirmPassword;

  bool get isValid =>
      Formz.validate([displayName, email, password, confirmPassword]);

  SignUpFormError? get firstError {
    if (displayName.displayError != null) return SignUpFormError.emptyName;
    switch (email.displayError) {
      case EmailError.empty:
        return SignUpFormError.emptyEmail;
      case EmailError.invalid:
        return SignUpFormError.invalidEmail;
      case null:
        break;
    }
    if (password.displayError != null) return SignUpFormError.weakPassword;
    return switch (confirmPassword.displayError) {
      ConfirmPasswordError.empty => SignUpFormError.emptyConfirm,
      ConfirmPasswordError.mismatch => SignUpFormError.mismatch,
      null => null,
    };
  }

  SignUpFormState copyWith({
    DisplayName? displayName,
    Email? email,
    Password? password,
    ConfirmPassword? confirmPassword,
  }) =>
      SignUpFormState(
        displayName: displayName ?? this.displayName,
        email: email ?? this.email,
        password: password ?? this.password,
        confirmPassword: confirmPassword ?? this.confirmPassword,
      );
}

class SignUpFormController extends StateNotifier<SignUpFormState> {
  SignUpFormController(this._ref) : super(const SignUpFormState());

  final Ref _ref;

  void onDisplayNameChanged(String value) =>
      state = state.copyWith(displayName: DisplayName.dirty(value));

  void onEmailChanged(String value) =>
      state = state.copyWith(email: Email.dirty(value));

  /// Al cambiar el password hay que revalidar la confirmación: dejaba de
  /// coincidir sin que el usuario tocara ese campo.
  void onPasswordChanged(String value) {
    final confirm = state.confirmPassword;
    state = state.copyWith(
      password: Password.dirty(value),
      confirmPassword: confirm.isPure
          ? ConfirmPassword.pure(password: value)
          : ConfirmPassword.dirty(password: value, value: confirm.value),
    );
  }

  void onConfirmPasswordChanged(String value) => state = state.copyWith(
        confirmPassword: ConfirmPassword.dirty(
          password: state.password.value,
          value: value,
        ),
      );

  /// Valida y, si todo está bien, crea la cuenta. Devuelve el error de
  /// validación a mostrar, o `null` si se procedió a registrar.
  Future<SignUpFormError?> signUp({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final trimmedName = displayName.trim();
    final trimmedEmail = email.trim();

    state = SignUpFormState(
      displayName: DisplayName.dirty(trimmedName),
      email: Email.dirty(trimmedEmail),
      password: Password.dirty(password),
      confirmPassword:
          ConfirmPassword.dirty(password: password, value: confirmPassword),
    );

    final error = state.firstError;
    if (error != null) return error;

    await _ref
        .read(authControllerProvider.notifier)
        .signUpWithEmail(trimmedEmail, password, trimmedName);
    return null;
  }
}

final signUpFormControllerProvider =
    StateNotifierProvider.autoDispose<SignUpFormController, SignUpFormState>(
  (ref) => SignUpFormController(ref),
);

/// Error de validación del formulario de recuperar contraseña.
enum ForgotPasswordFormError { emptyEmail, invalidEmail }

/// Estado del formulario de recuperar contraseña.
@immutable
class ForgotPasswordFormState {
  const ForgotPasswordFormState({this.email = const Email.pure()});

  final Email email;

  ForgotPasswordFormState copyWith({Email? email}) =>
      ForgotPasswordFormState(email: email ?? this.email);
}

/// Valida el email y, si está correcto, dispara el correo de reseteo de
/// contraseña de Firebase Auth.
class ForgotPasswordFormController
    extends StateNotifier<ForgotPasswordFormState> {
  ForgotPasswordFormController(this._ref)
      : super(const ForgotPasswordFormState());

  final Ref _ref;

  void onEmailChanged(String value) =>
      state = state.copyWith(email: Email.dirty(value));

  /// Valida y, si todo está bien, envía el correo de reseteo.
  ///
  /// `validationError` es un error de formulario (email vacío/inválido);
  /// `backendErrorCode` es el código devuelto por Firebase (ver
  /// `authErrorMessage`). Ambos `null` significa que el correo se envió.
  Future<
      ({
        ForgotPasswordFormError? validationError,
        String? backendErrorCode,
      })> submit(String email) async {
    final trimmedEmail = email.trim();
    final dirtyEmail = Email.dirty(trimmedEmail);
    state = ForgotPasswordFormState(email: dirtyEmail);

    final validationError = switch (dirtyEmail.displayError) {
      EmailError.empty => ForgotPasswordFormError.emptyEmail,
      EmailError.invalid => ForgotPasswordFormError.invalidEmail,
      null => null,
    };
    if (validationError != null) {
      return (validationError: validationError, backendErrorCode: null);
    }

    final backendErrorCode = await _ref
        .read(authControllerProvider.notifier)
        .sendPasswordResetEmail(trimmedEmail);
    return (validationError: null, backendErrorCode: backendErrorCode);
  }
}

final forgotPasswordFormControllerProvider = StateNotifierProvider.autoDispose<
    ForgotPasswordFormController, ForgotPasswordFormState>(
  (ref) => ForgotPasswordFormController(ref),
);
