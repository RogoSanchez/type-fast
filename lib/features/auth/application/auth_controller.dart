
import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:type_fast/core/network/network_diagnostics.dart';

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

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      return null;
    } catch (e) {
      return _friendlyError(e);
    }
  }

  Future<void> updateDisplayName(String displayName) async {
    try {
      state = const AuthState(status: AuthStatus.loading);
      await _ref.read(authRepositoryProvider).updateDisplayName(displayName);
      state = const AuthState(status: AuthStatus.idle);
      _ref.invalidate(currentUserProvider);
      _ref.invalidate(userPrefsProvider);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: await _friendlyError(e));
    }
  }

  Future<void> updateAvatarId(String avatarId) async {
    try {
      await _ref.read(authRepositoryProvider).updateAvatarId(avatarId);
      _ref.invalidate(currentUserProvider);
      _ref.invalidate(userPrefsProvider);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: await _friendlyError(e));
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
      state = AuthState(status: AuthStatus.error, error: await _friendlyError(e));
      rethrow;
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    state = const AuthState(status: AuthStatus.loading);
    try {
      await action();
      state = const AuthState(status: AuthStatus.idle);
    } catch (e) {
      state = AuthState(status: AuthStatus.error, error: await _friendlyError(e));
    }
  }

  /// Traduce errores de Firebase Auth / Google Sign-In a un código canónico.
  /// Ahora es async: cuando Firebase reporta `network-request-failed`,
  /// diferencia "sin internet" de "Google/Firebase bloqueado" antes de
  /// devolver el código, para poder sugerir VPN solo cuando corresponde.
  static Future<String?> _friendlyError(Object e) async {
    debugPrint('AuthController error: $e');
    if (e is fa.FirebaseAuthException) {
      if (e.code == 'network-request-failed') {
        return diagnoseNetworkIssue();
      }
      return switch (e.code) {
        'user-not-found' || 'invalid-credential' => 'invalid-credential',
        'cancelled-popup-request' => null,
        _ => e.code,
      };
    }
    if (e is GoogleSignInException) {
      return switch (e.code) {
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



final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);