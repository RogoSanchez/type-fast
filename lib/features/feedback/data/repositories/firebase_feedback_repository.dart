import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/feedback_draft.dart';
import '../../domain/repositories/feedback_repository.dart';

/// Implementación de [FeedbackRepository] sobre Firebase Realtime Database.
///
/// Escribe en `feedback/{pushId}` con `push()` (id único autogenerado) y un
/// timestamp `createdAt` para que el desarrollador pueda ordenar por fecha.
class FirebaseFeedbackRepository implements FeedbackRepository {
  FirebaseFeedbackRepository({FirebaseDatabase? database})
      : _db = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;

  DatabaseReference get _feedback => _db.ref('feedback');

  @override
  Future<void> submit(FeedbackDraft draft) async {
    final ref = _feedback.push();
    final payload = draft.toJson(platform: _platformName);
    await ref.set(payload);
  }

  String get _platformName => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    TargetPlatform.macOS => 'macos',
    TargetPlatform.windows => 'windows',
    TargetPlatform.linux => 'linux',
    TargetPlatform.fuchsia => 'fuchsia',
  };
}