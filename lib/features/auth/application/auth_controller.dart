import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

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

  Future<void> _run(Future<void> Function() action) async {
    state = const AuthState(status: AuthStatus.loading);
    try {
      await action();
      state = const AuthState(status: AuthStatus.idle);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: _friendlyError(e));
    }
  }

  /// Traduce errores de Firebase Auth a mensajes legibles para el usuario.
  static String _friendlyError(Object e) {
    if (e is fa.FirebaseAuthException) {
      return switch (e.code) {
        'invalid-email' => 'El email no es válido.',
        'user-disabled' => 'La cuenta fue deshabilitada.',
        'user-not-found' || 'invalid-credential' =>
          'Credenciales incorrectas.',
        'wrong-password' => 'Contraseña incorrecta.',
        'email-already-in-use' => 'Ya existe una cuenta con ese email.',
        'weak-password' => 'La contraseña es demasiado débil.',
        'too-many-requests' => 'Demasiados intentos. Inténtalo más tarde.',
        'network-request-failed' => 'Sin conexión a internet.',
        'cancelled-popup-request' => 'Inicio de sesión cancelado.',
        'operation-not-allowed' => 'Esta operación no está permitida.',
        _ => 'No se pudo iniciar sesión. Inténtalo de nuevo.',
      };
    }
    return 'No se pudo iniciar sesión. Inténtalo de nuevo.';
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);
