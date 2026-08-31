/// Opciones de avatar predefinidas, agrupadas por categoría, disponibles en
/// el perfil. Cada categoría usa un estilo distinto de DiceBear.
///
/// El `id` es lo que se persiste en Hive (`UserPrefs.avatarId`) y en la nube;
/// `options` alimenta al generador de avatares de DiceBear para producir un
/// SVG determinista por opción. No requiere subir assets.
///
/// `price` es el costo en monedas para desbloquear el avatar: solo `default`
/// es gratis, el resto vale 500. Por ahora es solo un dato del modelo:
/// todavía no hay lógica de compra ni de bloqueo/desbloqueo (eso llega en un
/// paso posterior), así que todos los avatares siguen siendo seleccionables
/// libremente sin importar su `price`.
enum AvatarCategory {
  robots('bottts-neutral'),
  criaturas('critters'),
  pixel('pixelbot'),
  emojis('fun_emoji');

  const AvatarCategory(this.styleId);

  /// Id del estilo DiceBear asociado a esta categoría.
  final String styleId;
}

class AvatarOption {
  const AvatarOption({
    required this.id,
    required this.category,
    this.price = 0,
    this.options = const {},
  });

  /// Identificador persistido en Hive/nube.
  final String id;

  /// Categoría (y por lo tanto estilo DiceBear) del avatar.
  final AvatarCategory category;

  /// Costo en monedas para desbloquear el avatar (`0` = gratis).
  final int price;

  /// Opciones del estilo DiceBear de la categoría (ojos, boca, color de fondo, etc.).
  final Map<String, Object?> options;
}

/// Set fijo de avatares disponibles, agrupados por categoría. El primero
/// actúa como fallback (`'default'`) para valores desconocidos guardados en
/// versiones previas.
const List<AvatarOption> avatarOptions = [
  // --- Robots (bottts-neutral) ---
  AvatarOption(
    id: 'default',
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'frame1',
      'mouthVariant': 'smile01',
      'backgroundColor': '#448ef4',
    },
  ),
  AvatarOption(
    id: 'fox',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'eva',
      'mouthVariant': 'smile02',
      'backgroundColor': '#e45e4d',
    },
  ),
  AvatarOption(
    id: 'cat',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'round',
      'mouthVariant': 'smile01',
      'backgroundColor': '#40a843',
    },
  ),
  AvatarOption(
    id: 'dog',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'roundFrame02',
      'mouthVariant': 'smile02',
      'backgroundColor': '#b46bd6',
    },
  ),
  AvatarOption(
    id: 'owl',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'roundFrame01',
      'mouthVariant': 'square01',
      'backgroundColor': '#9975ea',
    },
  ),
  AvatarOption(
    id: 'rocket',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'sensor',
      'mouthVariant': 'diagram',
      'backgroundColor': '#159fbf',
    },
  ),
  AvatarOption(
    id: 'star',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'glow',
      'mouthVariant': 'smile02',
      'backgroundColor': '#c67c11',
    },
  ),
  AvatarOption(
    id: 'robot',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'robocop',
      'mouthVariant': 'grill01',
      'backgroundColor': '#8f8f8f',
    },
  ),
  AvatarOption(
    id: 'ghost',
    price: 500,
    category: AvatarCategory.robots,
    options: {
      'eyesVariant': 'hearts',
      'mouthVariant': 'grill02',
      'backgroundColor': '#15a876',
    },
  ),

  // --- Criaturas (critters) ---
  AvatarOption(
    id: 'critter_fawn',
    price: 500,
    category: AvatarCategory.criaturas,
    options: {
      'eyesVariant': 'round',
      'mouthVariant': 'smile',
      'backgroundColor': '#f4a89b',
    },
  ),
  AvatarOption(
    id: 'critter_lynx',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'dots',
      'mouthVariant': 'grin',
      'backgroundColor': '#e0a12d',
    },
  ),
  AvatarOption(
    id: 'critter_owlet',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'bigPupils',
      'mouthVariant': 'laugh',
      'backgroundColor': '#7c6ae0',
    },
  ),
  AvatarOption(
    id: 'critter_frog',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'sideeye',
      'mouthVariant': 'teeth',
      'backgroundColor': '#3fae6c',
    },
  ),
  AvatarOption(
    id: 'critter_mouse',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'inward',
      'mouthVariant': 'ooh',
      'backgroundColor': '#c9576d',
    },
  ),
  AvatarOption(
    id: 'critter_wolf',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'mono',
      'mouthVariant': 'smirk',
      'backgroundColor': '#4a5a6a',
    },
  ),
  AvatarOption(
    id: 'critter_panda',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'uneven',
      'mouthVariant': 'wavy',
      'backgroundColor': '#2fa3a3',
    },
  ),
  AvatarOption(
    id: 'critter_cub',
    category: AvatarCategory.criaturas,
    price: 500,
    options: {
      'eyesVariant': 'trio',
      'mouthVariant': 'catMouth',
      'backgroundColor': '#d97b3f',
    },
  ),

  // --- Pixel (pixelbot) ---
  AvatarOption(
    id: 'pixel_scout',
    price: 500,
    category: AvatarCategory.pixel,
    options: {
      'eyesVariant': 'round',
      'mouthVariant': 'smile',
      'backgroundColor': '#3fbf6b',
    },
  ),
  AvatarOption(
    id: 'pixel_ranger',
    category: AvatarCategory.pixel,
    price: 500,
    options: {
      'eyesVariant': 'happy',
      'mouthVariant': 'bigSmile',
      'backgroundColor': '#e0574b',
    },
  ),
  AvatarOption(
    id: 'pixel_droid',
    category: AvatarCategory.pixel,
    price: 500,
    options: {
      'eyesVariant': 'blocks',
      'mouthVariant': 'flat',
      'backgroundColor': '#5f6b7a',
    },
  ),
  AvatarOption(
    id: 'pixel_sentry',
    category: AvatarCategory.pixel,
    price: 500,
    options: {
      'eyesVariant': 'soft',
      'mouthVariant': 'tiny',
      'backgroundColor': '#3f7fbf',
    },
  ),
  AvatarOption(
    id: 'pixel_nomad',
    category: AvatarCategory.pixel,
    price: 500,
    options: {
      'eyesVariant': 'tall',
      'mouthVariant': 'open',
      'backgroundColor': '#b8862d',
    },
  ),
  AvatarOption(
    id: 'pixel_glitch',
    category: AvatarCategory.pixel,
    price: 500,
    options: {
      'eyesVariant': 'slim',
      'mouthVariant': 'smile',
      'backgroundColor': '#8f4fc7',
    },
  ),
  AvatarOption(
    id: 'pixel_voyager',
    category: AvatarCategory.pixel,
    price: 500,
    options: {
      'eyesVariant': 'wide',
      'mouthVariant': 'bigSmile',
      'backgroundColor': '#159fbf',
    },
  ),

  // --- Emojis (fun_emoji) ---
  AvatarOption(
    id: 'emoji_cute',
    price: 500,
    category: AvatarCategory.emojis,
    options: {
      'eyesVariant': 'cute',
      'mouthVariant': 'cute',
      'backgroundColor': '#f4c542',
    },
  ),
  AvatarOption(
    id: 'emoji_love',
    category: AvatarCategory.emojis,
    price: 500,
    options: {
      'eyesVariant': 'love',
      'mouthVariant': 'kissHeart',
      'backgroundColor': '#e0577e',
    },
  ),
  AvatarOption(
    id: 'emoji_cool',
    category: AvatarCategory.emojis,
    price: 500,
    options: {
      'eyesVariant': 'shades',
      'mouthVariant': 'lilSmile',
      'backgroundColor': '#2d2d34',
    },
  ),
  AvatarOption(
    id: 'emoji_glasses',
    category: AvatarCategory.emojis,
    price: 500,
    options: {
      'eyesVariant': 'glasses',
      'mouthVariant': 'plain',
      'backgroundColor': '#3fae6c',
    },
  ),
  AvatarOption(
    id: 'emoji_drip',
    category: AvatarCategory.emojis,
    price: 500,
    options: {
      'eyesVariant': 'plain',
      'mouthVariant': 'drip',
      'backgroundColor': '#3f7fbf',
    },
  ),
  AvatarOption(
    id: 'emoji_shy',
    category: AvatarCategory.emojis,
    price: 500,
    options: {
      'eyesVariant': 'closed2',
      'mouthVariant': 'shy',
      'backgroundColor': '#c9576d',
    },
  ),
  AvatarOption(
    id: 'emoji_shout',
    category: AvatarCategory.emojis,
    price: 500,
    options: {
      'eyesVariant': 'crying',
      'mouthVariant': 'shout',
      'backgroundColor': '#d97b3f',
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

/// Avatares de una categoría dada, en el orden del catálogo.
List<AvatarOption> avatarOptionsFor(AvatarCategory category) =>
    avatarOptions.where((o) => o.category == category).toList();
