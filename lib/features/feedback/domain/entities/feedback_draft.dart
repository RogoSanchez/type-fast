/// Categorías de feedback que el usuario puede elegir.
enum FeedbackCategory { bug, idea, other }

/// Borrador de feedback enviado por el usuario (entrada de `feedback/` en RTDB).
class FeedbackDraft {
  const FeedbackDraft({
    required this.category,
    required this.message,
    required this.userId,
    required this.userName,
    this.isGuest = false,
  });

  final FeedbackCategory category;
  final String message;
  final String userId;
  final String userName;
  final bool isGuest;

  Map<String, dynamic> toJson({required String platform}) => {
    'category': category.name,
    'message': message,
    'userId': userId,
    'userName': userName,
    'isGuest': isGuest,
    'platform': platform,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
    'status': 'new',
  };
}