/// Opciones de avatar predefinidas (robots `bottts-neutral` de DiceBear)
/// disponibles en el perfil.
///
/// El `id` es lo que se persiste en Hive (`UserPrefs.avatarId`) y en la nube;
/// el `seed` y `options` alimentan al generador de avatares de DiceBear para
/// producir un SVG determinista por opción. No requiere subir assets.
class AvatarOption {
  const AvatarOption({
    required this.id,
    this.options = const {},
  });

  /// Identificador persistido en Hive/nube.
  final String id;


  /// Semilla del generador DiceBear (determinista por opción).

  /// Opciones del estilo `bottts-neutral` (ojos, boca y color de fondo).
  final Map<String, Object?> options;
}

/// Set fijo de avatares disponibles. El primero actúa como fallback
/// (`'default'`) para valores desconocidos guardados en versiones previas.
const List<AvatarOption> avatarOptions = [
  AvatarOption(
    id: 'default',
    options: {
      'eyesVariant': 'frame1',
      'mouthVariant': 'smile01',
      'backgroundColor': '#448ef4',
    },
  ),
  AvatarOption(
    id: 'fox',
    options: {
      'eyesVariant': 'eva',
      'mouthVariant': 'smile02',
      'backgroundColor': '#e45e4d',
    },
  ),
  AvatarOption(
    id: 'cat',
    options: {
      'eyesVariant': 'round',
      'mouthVariant': 'smile01',
      'backgroundColor': '#40a843',
    },
  ),
  AvatarOption(
    id: 'dog',
    options: {
      'eyesVariant': 'roundFrame02',
      'mouthVariant': 'smile02',
      'backgroundColor': '#b46bd6',
    },
  ),
  AvatarOption(
    id: 'owl',
    options: {
      'eyesVariant': 'roundFrame01',
      'mouthVariant': 'square01',
      'backgroundColor': '#9975ea',
    },
  ),
  AvatarOption(
    id: 'rocket',
    options: {
      'eyesVariant': 'sensor',
      'mouthVariant': 'diagram',
      'backgroundColor': '#159fbf',
    },
  ),
  AvatarOption(
    id: 'star',
    options: {
      'eyesVariant': 'glow',
      'mouthVariant': 'smile02',
      'backgroundColor': '#c67c11',
    },
  ),
  AvatarOption(
    id: 'robot',
    options: {
      'eyesVariant': 'robocop',
      'mouthVariant': 'grill01',
      'backgroundColor': '#8f8f8f',
    },
  ),
  AvatarOption(
    id: 'ghost',
    options: {
      'eyesVariant': 'hearts',
      'mouthVariant': 'grill02',
      'backgroundColor': '#15a876',
    },
  ),
];

/// Devuelve la opción para [id]; si el id es desconocido o nulo, cae al
/// avatar por defecto (fallback).
AvatarOption avatarOptionFor(String? id) {
  for (final option in avatarOptions) {
    if (option.id == id) return option;
  }
  return avatarOptions.first;
}
