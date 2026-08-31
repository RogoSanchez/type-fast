import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/auth/application/auth_form_controllers.dart';
import 'package:type_fast/features/auth/domain/inputs/auth_inputs.dart';

/// Las reglas de validación de auth vivían dentro de las pantallas; ahora son
/// `FormzInput` puros y se pueden testear sin levantar widgets.
void main() {
  group('Email', () {
    test('vacío o solo espacios', () {
      expect(const Email.dirty('').error, EmailError.empty);
      expect(const Email.dirty('   ').error, EmailError.empty);
    });

    test('sin arroba, sin dominio o con espacios es inválido', () {
      expect(const Email.dirty('ana').error, EmailError.invalid);
      expect(const Email.dirty('ana@').error, EmailError.invalid);
      expect(const Email.dirty('ana@dominio').error, EmailError.invalid);
      expect(const Email.dirty('a na@x.com').error, EmailError.invalid);
    });

    test('válido, ignorando espacios alrededor', () {
      expect(const Email.dirty('ana@dominio.com').error, isNull);
      expect(const Email.dirty('  ana@dominio.com  ').error, isNull);
    });

    test('pure no muestra error aunque sea inválido', () {
      const input = Email.pure();
      expect(input.error, EmailError.empty);
      expect(input.displayError, isNull);
    });
  });

  group('Password (registro)', () {
    test('vacía', () {
      expect(const Password.dirty('').error, PasswordError.empty);
    });

    test('más corta que el mínimo', () {
      expect(const Password.dirty('12345').error, PasswordError.tooShort);
    });

    test('con el largo mínimo es válida', () {
      expect(const Password.dirty('123456').error, isNull);
    });
  });

  group('LoginPassword', () {
    test('solo exige que no esté vacía: no aplica el mínimo del registro', () {
      expect(const LoginPassword.dirty('').error, PasswordError.empty);
      expect(const LoginPassword.dirty('123').error, isNull);
    });
  });

  group('ConfirmPassword', () {
    test('vacía', () {
      expect(
        const ConfirmPassword.dirty(password: 'secreta1', value: '').error,
        ConfirmPasswordError.empty,
      );
    });

    test('no coincide', () {
      expect(
        const ConfirmPassword.dirty(password: 'secreta1', value: 'otra').error,
        ConfirmPasswordError.mismatch,
      );
    });

    test('coincide', () {
      expect(
        const ConfirmPassword.dirty(password: 'secreta1', value: 'secreta1')
            .error,
        isNull,
      );
    });
  });

  group('LoginFormState.firstError — precedencia', () {
    test('email vacío gana sobre password vacío', () {
      const state = LoginFormState(
        email: Email.dirty(''),
        password: LoginPassword.dirty(''),
      );
      expect(state.firstError, LoginFormError.emptyEmail);
    });

    test('email inválido antes que password', () {
      const state = LoginFormState(
        email: Email.dirty('ana'),
        password: LoginPassword.dirty(''),
      );
      expect(state.firstError, LoginFormError.invalidEmail);
    });

    test('con el email correcto reporta el password', () {
      const state = LoginFormState(
        email: Email.dirty('ana@dominio.com'),
        password: LoginPassword.dirty(''),
      );
      expect(state.firstError, LoginFormError.emptyPassword);
    });

    test('formulario completo: sin errores y válido', () {
      const state = LoginFormState(
        email: Email.dirty('ana@dominio.com'),
        password: LoginPassword.dirty('secreta'),
      );
      expect(state.firstError, isNull);
      expect(state.isValid, isTrue);
    });
  });

  group('SignUpFormState.firstError — precedencia', () {
    SignUpFormState build({
      String name = 'Ana',
      String email = 'ana@dominio.com',
      String password = 'secreta1',
      String? confirm,
    }) =>
        SignUpFormState(
          displayName: DisplayName.dirty(name),
          email: Email.dirty(email),
          password: Password.dirty(password),
          confirmPassword: ConfirmPassword.dirty(
            password: password,
            value: confirm ?? password,
          ),
        );

    test('el nombre vacío se reporta primero', () {
      expect(build(name: '', email: '').firstError, SignUpFormError.emptyName);
    });

    test('email vacío e inválido se distinguen', () {
      expect(build(email: '').firstError, SignUpFormError.emptyEmail);
      expect(build(email: 'ana').firstError, SignUpFormError.invalidEmail);
    });

    test('password débil antes que la confirmación', () {
      expect(
        build(password: '123', confirm: '').firstError,
        SignUpFormError.weakPassword,
      );
    });

    test('confirmación vacía y no coincidente se distinguen', () {
      expect(build(confirm: '').firstError, SignUpFormError.emptyConfirm);
      expect(build(confirm: 'otra').firstError, SignUpFormError.mismatch);
    });

    test('formulario completo: sin errores y válido', () {
      final state = build();
      expect(state.firstError, isNull);
      expect(state.isValid, isTrue);
    });
  });
}
