import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementación de [AuthRepository] sobre Firebase Auth + RTDB.
///
/// Los **datos de usuario** (nombre y avatar) viven en la nube:
/// - `displayName` -> perfil de Firebase Auth (se setea al registrarse o al
///   actualizarlo desde ajustes).
/// - `avatarId`    -> nodo `users/{uid}/avatarId` de Realtime Database.
///
/// Las preferencias locales (sonido, etc.) quedan en Hive (`UserPrefsRepository`);
/// este repositorio NO toca preferencias.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({fa.FirebaseAuth? auth, FirebaseDatabase? database})
      : _auth = auth ?? fa.FirebaseAuth.instance,
        _db = database ?? FirebaseDatabase.instance;

  final fa.FirebaseAuth _auth;
  final FirebaseDatabase _db;
  bool _googleInitialized = false;

  DatabaseReference _users([String? uid]) => _db.ref('users/${uid ?? ''}');

  @override
  Stream<UserProfile?> authStateChanges() {
    // `asyncMap`: el perfil se lee de la nube (avatarId en RTDB), así que
    // cada cambio de sesión dispara una lectura.
    return _auth.authStateChanges().asyncMap((u) async {
      if (u == null) return null;
      return _toProfile(u);
    });
  }

  /// Construye el [UserProfile] leyendo los datos de usuario de la nube.
  Future<UserProfile> _toProfile(fa.User u) async {
    String avatarId = 'default';
    try {
      final snap = await _users(u.uid).child('avatarId').once();
      avatarId = snap.snapshot.value as String? ?? 'default';
    } catch (_) {
      // Sin red o nodo ausente: se mantiene el avatar por defecto.
    }

    return UserProfile(
      id: u.uid,
      displayName: _resolveDisplayName(u),
      avatarId: avatarId,
      isGuest: u.isAnonymous,
    );
  }

  /// Prioriza el nombre de la cuenta (nube); para cuentas de correo sin
  /// displayName usa la parte local del email (antes de `@`) en vez de
  /// mostrar el correo completo en la bienvenida.
  String _resolveDisplayName(fa.User u) {
    final fromAuth = u.displayName?.trim() ?? '';
    if (fromAuth.isNotEmpty) return fromAuth;
    if (u.isAnonymous) return 'Invitado';
    final local = (u.email ?? '').split('@').first.trim();
    return local.isNotEmpty ? local : 'Usuario';
  }

  @override
  Future<UserProfile?> signInWithGoogle() async {
    final g = GoogleSignIn.instance;
    if (!_googleInitialized) {
      await g.initialize();
      _googleInitialized = true;
    }

    final account = await g.authenticate();
    final auth = account.authentication;
    final credential = fa.GoogleAuthProvider.credential(
      idToken: auth.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    return _toProfile(result.user!);
  }

  @override
  Future<UserProfile?> signInWithEmail(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toProfile(result.user!);
  }

  @override
  Future<UserProfile?> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user;
    if (user == null) return null;
    // Firebase no asigna displayName al crear con email/password. Sin esto,
    // el saludo del Home caería al email en vez de mostrar el nombre de
    // usuario elegido en el registro.
    await user.updateProfile(displayName: displayName);
    // Persistir el nombre también en RTDB para que cualquier cliente lo
    // lea de la nube (fuente de verdad única para datos de usuario).
    await _users(user.uid).update({'displayName': displayName});
    await user.reload();
    return _toProfile(user);
  }

  @override
  Future<UserProfile?> signInAsGuest() async {
    final result = await _auth.signInAnonymously();
    return _toProfile(result.user!);
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) return;
    // Nombre visible en Firebase Auth (lo lee la bienvenida y el perfil).
    await user.updateProfile(displayName: displayName);
    // Y en RTDB por si otros clientes/servicios leen `users/{uid}`.
    await _users(user.uid).update({'displayName': displayName});
  }

  @override
  Future<void> updateAvatarId(String avatarId) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _users(user.uid).update({'avatarId': avatarId});
  }

  @override
  Future<void> signOut() async {
    // Solo cerrar sesión de Google si se usó Google en esta sesión.
    // Con google_sign_in v7+ llamar a signOut() sin inicializar puede lanzar.
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Si Google no está inicializado o falla al cerrar, no bloquear el
      // cierre de sesión de Firebase Auth.
    }
    await _auth.signOut();
  }
}
