import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:type_fast/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:type_fast/features/auth/data/repositories/user_prefs_repository.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/auth/domain/repositories/auth_repository.dart';
import 'package:type_fast/features/feedback/application/feedback_controller.dart';
import 'package:type_fast/features/feedback/data/repositories/firebase_feedback_repository.dart';
import 'package:type_fast/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:type_fast/features/history/data/hive_history_repository.dart';
import 'package:type_fast/features/history/domain/repositories/history_repository.dart';
import 'package:type_fast/features/matchmaking/data/repositories/firebase_match_repository.dart';
import 'package:type_fast/features/matchmaking/data/repositories/firebase_room_repository.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/match_repository.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/room_repository.dart';

/// Repositorios base. Se pueden sustituir por mocks en tests.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(),
);

final matchRepositoryProvider = Provider<MatchRepository>(
  (ref) => FirebaseMatchRepository(),
);

final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => FirebaseRoomRepository(),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HiveHistoryRepository(),
);

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => FirebaseFeedbackRepository(),
);

final feedbackControllerProvider =
    StateNotifierProvider<FeedbackController, FeedbackState>(
  (ref) => FeedbackController(ref.watch(feedbackRepositoryProvider), ref),
);

/// Usuario autenticado actualmente (reacciona a cambios de sesión).
final currentUserProvider = StreamProvider<UserProfile?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Preferencias locales del perfil (avatar, nombre, ajustes generales).
final userPrefsRepositoryProvider = Provider<UserPrefsRepository>(
  (ref) => UserPrefsRepository(),
);

final userPrefsProvider = FutureProvider<UserPrefs>(
  (ref) => ref.watch(userPrefsRepositoryProvider).load(),
);
