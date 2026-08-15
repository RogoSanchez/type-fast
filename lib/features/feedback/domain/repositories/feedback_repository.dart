import '../entities/feedback_draft.dart';

/// Guarda el feedback del usuario en Firebase Realtime Database
/// (nodo `feedback/`), donde el desarrollador lo lee desde la consola.
abstract interface class FeedbackRepository {
  Future<void> submit(FeedbackDraft draft);
}