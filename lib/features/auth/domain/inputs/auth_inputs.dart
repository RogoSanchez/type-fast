import 'package:formz/formz.dart';

/// Inputs validados de los formularios de auth (login y registro).
///
/// Son las reglas de dominio que antes vivían dentro de las pantallas. Al ser
/// lógica pura se testean sin widgets, y login y registro comparten [Email] y
/// [Password] en vez de duplicar las reglas.
///
/// `displayError` (de `formz`) devuelve `null` mientras el input está *pure*
/// (sin tocar), así la UI no muestra errores en campos vírgenes.

enum EmailError { empty, invalid }

class Email extends FormzInput<String, EmailError> {
  const Email.pure() : super.pure('');
  const Email.dirty([super.value = '']) : super.dirty();

  static final _regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  EmailError? validator(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return EmailError.empty;
    if (!_regex.hasMatch(trimmed)) return EmailError.invalid;
    return null;
  }
}

enum PasswordError { empty, tooShort }

class Password extends FormzInput<String, PasswordError> {
  const Password.pure() : super.pure('');
  const Password.dirty([super.value = '']) : super.dirty();

  /// Mínimo exigido por Firebase Auth.
  static const minLength = 6;

  @override
  PasswordError? validator(String value) {
    if (value.isEmpty) return PasswordError.empty;
    if (value.length < minLength) return PasswordError.tooShort;
    return null;
  }
}

/// Password del login: solo exige que no esté vacío.
///
/// La regla de longitud mínima aplica al **crear** una cuenta; en el login
/// pedirla filtraría credenciales antiguas más cortas con un mensaje
/// equivocado ("muy corta" en vez de "incorrecta").
class LoginPassword extends FormzInput<String, PasswordError> {
  const LoginPassword.pure() : super.pure('');
  const LoginPassword.dirty([super.value = '']) : super.dirty();

  @override
  PasswordError? validator(String value) =>
      value.isEmpty ? PasswordError.empty : null;
}

enum ConfirmPasswordError { empty, mismatch }


class ConfirmPassword extends FormzInput<String, ConfirmPasswordError> {
  const ConfirmPassword.pure({this.password = ''}) : super.pure('');
  const ConfirmPassword.dirty({this.password = '', String value = ''})
      : super.dirty(value);

  /// Password contra el que se compara.
  final String password;

  @override
  ConfirmPasswordError? validator(String value) {
    if (value.isEmpty) return ConfirmPasswordError.empty;
    if (value != password) return ConfirmPasswordError.mismatch;
    return null;
  }
}

enum DisplayNameError { empty }

class DisplayName extends FormzInput<String, DisplayNameError> {
  const DisplayName.pure() : super.pure('');
  const DisplayName.dirty([super.value = '']) : super.dirty();

  @override
  DisplayNameError? validator(String value) =>
      value.trim().isEmpty ? DisplayNameError.empty : null;
}
