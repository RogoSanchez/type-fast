import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../auth/domain/entities/user_profile.dart';
import '../domain/entities/feedback_draft.dart';
import '../domain/repositories/feedback_repository.dart';

/// Estado del envío de feedback.
enum FeedbackStatus { idle, submitting, success, error }

/// Estado inmutable del [FeedbackController].
class FeedbackState {
  const FeedbackState({
    this.status = FeedbackStatus.idle,
    this.error,
  });

  final FeedbackStatus status;
  final String? error;

  FeedbackState copyWith({FeedbackStatus? status, String? error}) =>
      FeedbackState(
        status: status ?? this.status,
        // Un éxito/estado limpio borra el error anterior.
        error: status == FeedbackStatus.success ? null : error,
      );
}

/// Controla el envío de feedback a Firebase Realtime Database.
///
/// Dispara una sola acción ([submit]) y expone el estado inmediato
/// (`submitting` / `success` / `error`) para que la UI deshabilite el botón y
/// muestre snackbars. No navega: la pantalla lo hace al ver `success`.
class FeedbackController extends StateNotifier<FeedbackState> {
  FeedbackController(this._repo, this._ref) : super(const FeedbackState());

  final FeedbackRepository _repo;
  final Ref _ref;

  static const _genericError = 'No se pudo enviar el feedback. Inténtalo de nuevo.';

  UserProfile? get _user => _ref.read(currentUserProvider).value;

  Future<void> submit({
    required FeedbackCategory category,
    required String message,
  }) async {
    final user = _user;
    final userName = user?.displayName.isNotEmpty == true
        ? user!.displayName
        : 'Jugador';

    state = state.copyWith(status: FeedbackStatus.submitting);
    try {
      await _repo.submit(
        FeedbackDraft(
          category: category,
          message: message.trim(),
          userId: user?.id ?? 'guest',
          userName: userName,
          isGuest: user?.isGuest ?? true,
        ),
      );
      state = state.copyWith(status: FeedbackStatus.success);
    } catch (_) {
      state = state.copyWith(status: FeedbackStatus.error, error: _genericError);
    }
  }
}
