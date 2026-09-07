import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/providers.dart';
import '../../../../l10n/app_localizations.dart';

enum AuthStatus { idle, loading, error }

class AuthState {
  const AuthState({
    this.status = AuthStatus.idle,
    this.error,
  });

  final AuthStatus status;
  final String? error;

  AuthState copyWith({AuthStatus? status, String? error}) =>
      AuthState(status: status ?? this.status, error: error);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthState());

  final Ref _ref;

  Future<void> signInWithGoogle() async {
    await _run(() => _ref.read(authRepositoryProvider).signInWithGoogle());
  }

  Future<void> signInWithEmail(String email, String password) async {
    await _run(
      () => _ref.read(authRepositoryProvider).signInWithEmail(email, password),
    );
  }

  Future<void> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    await _run(
      () => _ref
          .read(authRepositoryProvider)
          .signUpWithEmail(email, password, displayName),
    );
  }

  Future<void> signInAsGuest() async {
    await _run(() => _ref.read(authRepositoryProvider).signInAsGuest());
  }

  /// A diferencia del resto de acciones, NO pasa por [_run]: el estado
  /// (`AuthState`) es global y lo observa [LoginScreen] tanto para su
  /// indicador de "Autenticando..." como para su dialog de error — si esta
  /// acción lo tocara, un fallo al recuperar contraseña dispararía también
  /// el dialog de error del login por encima del propio dialog de
  /// recuperación. En su lugar, devuelve directamente el código de error
  /// (o `null` si se envió bien) para que el dialog lo muestre inline.
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      return null;
    } catch (e) {
      return _friendlyError(e);
    }
  }

  /// Actualiza el nombre de usuario en la nube y refresca el perfil actual.
  Future<void> updateDisplayName(String displayName) async {
    try {
      state = const AuthState(status: AuthStatus.loading);
      await _ref.read(authRepositoryProvider).updateDisplayName(displayName);
      state = const AuthState(status: AuthStatus.idle);
      // El `UserProfile` emitido por `currentUserProvider` debe reflejar el
      // nuevo nombre de la nube de inmediato (bienvenida y perfil).
      _ref.invalidate(currentUserProvider);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: _friendlyError(e));
    }
  }

  /// Actualiza el avatar en la nube y refresca el perfil actual.
  Future<void> updateAvatarId(String avatarId) async {
    try {
      await _ref.read(authRepositoryProvider).updateAvatarId(avatarId);
      _ref.invalidate(currentUserProvider);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: _friendlyError(e));
    }
  }

  Future<void> signOut() async {
    await _ref.read(authRepositoryProvider).signOut();
  }

  Future<void> deleteAccount() async {
    state = const AuthState(status: AuthStatus.loading);
    try {
      await _ref.read(authRepositoryProvider).deleteAccount();
      state = const AuthState(status: AuthStatus.idle);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: _friendlyError(e));
      rethrow;
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    state = const AuthState(status: AuthStatus.loading);
    try {
      await action();
      state = const AuthState(status: AuthStatus.idle);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: _friendlyError(e));
    }
  }

  /// Traduce errores de Firebase Auth a un código canónico de error.
  /// La capa de UI (que tiene BuildContext) convierte ese código en un
  /// mensaje localizado vía [authErrorMessage]. Devuelve `null` cuando no
  /// hay que mostrar nada (p. ej. el usuario canceló el flujo de Google).
  static String? _friendlyError(Object e) {
    // TODO(debug): quitar una vez diagnosticado el error de login con Google.
    debugPrint('AuthController error: $e');
    if (e is fa.FirebaseAuthException) {
      return switch (e.code) {
        'user-not-found' || 'invalid-credential' => 'invalid-credential',
        'cancelled-popup-request' => null,
        _ => e.code,
      };
    }
    if (e is GoogleSignInException) {
      return switch (e.code) {
        // El usuario cerró/vendió el flujo: no es un error, no molestar.
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted ||
        GoogleSignInExceptionCode.uiUnavailable =>
          null,
        GoogleSignInExceptionCode.clientConfigurationError ||
        GoogleSignInExceptionCode.providerConfigurationError =>
          'google-not-configured',
        _ => 'sign-in-failed-google',
      };
    }
    return 'sign-in-failed';
  }
}

/// Resuelve el mensaje de error localizado a partir del código emitido por
/// [AuthController]. Se invoca desde la capa de UI, que es la que tiene
/// acceso a `AppLocalizations` (p. ej. `authErrorMessage(context.l10n, code)`).
String authErrorMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'invalid-email' => l10n.authErrorInvalidEmail,
    'user-disabled' => l10n.authErrorUserDisabled,
    'invalid-credential' => l10n.authErrorInvalidCredentials,
    'wrong-password' => l10n.authErrorWrongPassword,
    'email-already-in-use' => l10n.authErrorEmailInUse,
    'weak-password' => l10n.authErrorWeakPassword,
    'too-many-requests' => l10n.authErrorTooManyRequests,
    'network-request-failed' => l10n.authErrorNoConnection,
    'operation-not-allowed' => l10n.authErrorOperationNotAllowed,
    'google-not-configured' => l10n.authErrorGoogleNotConfigured,
    'sign-in-failed-google' => l10n.authErrorSignInFailedGoogle,
    _ => l10n.authErrorSignInFailed,
  };
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);
