import '../entities/user_profile.dart';

abstract interface class AuthRepository {
  Stream<UserProfile?> authStateChanges();

  Future<UserProfile?> signInWithGoogle();

  Future<UserProfile?> signInWithEmail(String email, String password);

  /// Crea una cuenta con correo y contraseña y le asigna el nombre de
  /// usuario (`displayName`) en el perfil de Firebase.
  Future<UserProfile?> signUpWithEmail(
    String email,
    String password,
    String displayName,
  );

  /// Actualiza el nombre de usuario en la nube (perfil de Firebase Auth y
  /// nodo `users/{uid}` de RTDB).
  Future<void> updateDisplayName(String displayName);

  /// Actualiza el avatar (ícono) del usuario en la nube (`users/{uid}`).
  Future<void> updateAvatarId(String avatarId);

  Future<UserProfile?> signInAsGuest();

  Future<void> signOut();
}