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

  /// Suma (o resta, con [delta] negativo) monedas al saldo del usuario en la
  /// nube (`users/{uid}/coins`), sin bajar de cero.
  Future<void> addCoins(int delta);

  /// Desbloquea [avatarId] descontando [price] monedas del saldo en la nube
  /// (`users/{uid}/coins` y `users/{uid}/unlockedAvatars`), de forma atómica.
  ///
  /// Lanza `AvatarAlreadyOwnedException` si ya estaba desbloqueado o
  /// `InsufficientCoinsException` si el saldo no alcanza; en ambos casos no
  /// modifica nada.
  Future<void> unlockAvatar(String avatarId, int price);

  Future<UserProfile?> signInAsGuest();

  /// Dispara el correo de reseteo de contraseña de Firebase Auth para
  /// [email]. Firebase no revela si el correo existe o no (evita enumerar
  /// cuentas); los errores posibles son de formato/red/límite de intentos.
  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<void> deleteAccount();
}