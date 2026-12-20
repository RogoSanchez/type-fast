/// Se lanza al intentar comprar un avatar sin monedas suficientes.
class InsufficientCoinsException implements Exception {
  const InsufficientCoinsException();
}

/// Se lanza al intentar comprar un avatar que el usuario ya desbloqueó.
class AvatarAlreadyOwnedException implements Exception {
  const AvatarAlreadyOwnedException();
}
