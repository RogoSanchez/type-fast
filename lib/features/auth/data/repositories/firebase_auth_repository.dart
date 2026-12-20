import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/errors/avatar_purchase_exception.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import 'user_prefs_repository.dart';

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
  /// [googleServerClientId] es el *web client ID* del proyecto Firebase
  /// (client de tipo "Web" en la consola). Es lo que permite que
  /// `google_sign_in` devuelva el `idToken`, imprescindible para firmar en
  /// Firebase con `GoogleAuthProvider`. Sin él, el `idToken` llega nulo y el
  /// login con Google falla en runtime.
  FirebaseAuthRepository({
    fa.FirebaseAuth? auth,
    FirebaseDatabase? database,
    UserPrefsRepository? userPrefsRepository,
    this.googleServerClientId,
  })  : _auth = auth ?? fa.FirebaseAuth.instance,
        _db = database ?? FirebaseDatabase.instance,
        _userPrefs = userPrefsRepository ?? UserPrefsRepository();

  final fa.FirebaseAuth _auth;
  final FirebaseDatabase _db;
  final UserPrefsRepository _userPrefs;
  final String? googleServerClientId;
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

  /// Ventana máxima para leer el nodo `users/{uid}` de RTDB al resolver el
  /// perfil. Sin red (o con conexión mala), esta lectura puede quedarse
  /// esperando indefinidamente a que el SDK reconecte: sin este timeout,
  /// `authStateChanges()` nunca emite y toda la app (empezando por el
  /// splash) queda congelada esperando un perfil que nunca llega.
  static const _profileFetchTimeout = Duration(seconds: 10);

  /// Construye el [UserProfile] leyendo los datos de usuario de la nube.
  ///
  /// Si la lectura de RTDB falla (timeout, reconexión lenta al recién abrir
  /// la app...), en vez de caer a avatar/monedas en blanco se usa la última
  /// copia local conocida de ese perfil (`readCachedCloudProfile`): así el
  /// usuario no ve su cuenta "reseteada" solo porque esta lectura puntual no
  /// llegó a tiempo. Toda lectura exitosa actualiza ese caché.
  Future<UserProfile> _toProfile(fa.User u) async {
    final cached = _userPrefs.readCachedCloudProfile();
    String avatarId = cached?.avatarId ?? 'default';
    String? storedName = cached?.displayName;
    int coins = cached?.coins ?? 0;
    Set<String> unlockedAvatarIds = cached?.unlockedAvatarIds ?? const {'default'};
    try {
      final snap = await _users(u.uid).once().timeout(_profileFetchTimeout);
      final data = snap.snapshot.value;
      if (data is Map) {
        avatarId = (data['avatarId'] as String?) ?? 'default';
        storedName = data['displayName'] as String?;
        coins = (data['coins'] as num?)?.toInt() ?? 0;
        final unlockedRaw = data['unlockedAvatars'];
        unlockedAvatarIds = unlockedRaw is Map
            ? {
                'default',
                for (final entry in unlockedRaw.entries)
                  if (entry.value == true) entry.key as String,
              }
            : const {'default'};
      } else {
        final aSnap = await _users(u.uid)
            .child('avatarId')
            .once()
            .timeout(_profileFetchTimeout);
        avatarId = aSnap.snapshot.value as String? ?? 'default';
      }
      await _userPrefs.cacheCloudProfile(
        avatarId: avatarId,
        displayName: storedName ?? '',
        coins: coins,
        unlockedAvatarIds: unlockedAvatarIds,
      );
    } catch (_) {
      // Sin red, nodo ausente o timeout: se mantiene lo último cacheado
      // (o el default si nunca hubo una lectura exitosa antes).
    }

    final displayName = (storedName?.trim().isNotEmpty == true)
        ? storedName!.trim()
        : _resolveDisplayName(u);

    return UserProfile(
      id: u.uid,
      displayName: displayName,
      avatarId: avatarId,
      isGuest: u.isAnonymous,
      coins: coins,
      unlockedAvatarIds: unlockedAvatarIds,
    );
  }

  /// Prioriza siempre el `displayName` de la cuenta. Nunca deriva el nombre
  /// del correo: si no hay displayName usa 'Usuario'/'Invitado'.
  String _resolveDisplayName(fa.User u) {
    final fromAuth = u.displayName?.trim() ?? '';
    if (fromAuth.isNotEmpty) return fromAuth;
    if (u.isAnonymous) return 'Invitado';
    return 'Usuario';
  }

  Future<void> _syncUserNode(fa.User u, String displayName, String avatarId) async {
    try {
      await _users(u.uid).update({
        'displayName': displayName,
        'avatarId': avatarId,
      });
    } catch (_) {
      // Best-effort: si no hay red, se sincronizará en próximo login
    }
  }

  @override
  Future<UserProfile?> signInWithGoogle() async {
    final g = GoogleSignIn.instance;
    if (!_googleInitialized) {
      await g.initialize(
        // El web client ID (serverClientId) es el que permite obtener el
        // idToken para autenticar contra Firebase.
        serverClientId: googleServerClientId,
      );
      _googleInitialized = true;
    }

    final account = await g.authenticate();
    final idToken = account.authentication.idToken;

    // Si falta el idToken (no hay web client ID configurado), fallar con un
    // error claro en vez de dejar que Firebase lance un mensaje confuso.
    if (idToken == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
        description:
            'No se pudo obtener el token de Google. Falta el web client ID '
            'en la configuración de Firebase.',
      );
    }

    final credential = fa.GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);
    final user = result.user!;
    final profile = await _toProfile(user);
    // Asegura nodo users/{uid} tanto para cuentas conectadas como invitadas
    await _syncUserNode(user, profile.displayName, profile.avatarId);
    return profile;
  }

  @override
  Future<UserProfile?> signInWithEmail(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    final profile = await _toProfile(user);
    await _syncUserNode(user, profile.displayName, profile.avatarId);
    return profile;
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
    final user = result.user!;
    final profile = await _toProfile(user);
    await _syncUserNode(user, profile.displayName, profile.avatarId);
    return profile;
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.updateProfile(displayName: displayName);
    await _users(user.uid).update({'displayName': displayName});
    try {
      await user.reload();
    } catch (_) {}
    final cached = _userPrefs.readCachedCloudProfile();
    await _userPrefs.cacheCloudProfile(
      avatarId: cached?.avatarId ?? 'default',
      displayName: displayName,
      coins: cached?.coins ?? 0,
      unlockedAvatarIds: cached?.unlockedAvatarIds ?? const {'default'},
    );
    await _userPrefs.setDisplayName(displayName);
  }

  @override
  Future<void> updateAvatarId(String avatarId) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _users(user.uid).update({'avatarId': avatarId});
    final cached = _userPrefs.readCachedCloudProfile();
    if (cached != null) {
      await _userPrefs.cacheCloudProfile(
        avatarId: avatarId,
        displayName: cached.displayName,
        coins: cached.coins,
        unlockedAvatarIds: cached.unlockedAvatarIds,
      );
    }
    await _userPrefs.setAvatarId(avatarId);
  }

  @override
  Future<void> addCoins(int delta) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _users(user.uid).child('coins').runTransaction((current) {
      final currentCoins = current is int ? current : (current as num?)?.toInt() ?? 0;
      final next = (currentCoins + delta).clamp(0, 1 << 31);
      return Transaction.success(next);
    });
  }

  @override
  Future<void> unlockAvatar(String avatarId, int price) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Transacción sobre el nodo completo (no solo `coins`) para que "ya
    // desbloqueado" y "descontar monedas" sean atómicos entre sí: dos
    // compras concurrentes del mismo avatar no deben poder descontar el
    // precio dos veces.
    final result = await _users(user.uid).runTransaction((current) {
      final data = current is Map
          ? Map<String, dynamic>.from(current)
          : <String, dynamic>{};
      final unlocked = data['unlockedAvatars'] is Map
          ? Map<String, dynamic>.from(data['unlockedAvatars'] as Map)
          : <String, dynamic>{};

      if (unlocked[avatarId] == true) return Transaction.abort();

      final coins = (data['coins'] as num?)?.toInt() ?? 0;
      if (coins < price) return Transaction.abort();

      data['coins'] = coins - price;
      unlocked[avatarId] = true;
      data['unlockedAvatars'] = unlocked;
      return Transaction.success(data);
    });

    if (result.committed) return;

    final current = result.snapshot.value;
    final unlockedRaw = current is Map ? current['unlockedAvatars'] : null;
    if (unlockedRaw is Map && unlockedRaw[avatarId] == true) {
      throw const AvatarAlreadyOwnedException();
    }
    throw const InsufficientCoinsException();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final uid = user.uid;
    try {
      await _db.ref('users/$uid').remove();
    } catch (_) {}
    try {
      await user.delete();
    } on fa.FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') rethrow;
    }
    try {
      if (Hive.isBoxOpen('userPrefs')) await Hive.box('userPrefs').clear();
      if (Hive.isBoxOpen('matchHistory')) {
        await Hive.box<List>('matchHistory').clear();
      }
    } catch (_) {}
    await signOut();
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
