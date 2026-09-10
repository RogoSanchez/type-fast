import 'package:dicebear_core/dicebear_core.dart';
import 'package:dicebear_styles/bottts_neutral.dart';
import 'package:dicebear_styles/critters.dart';
import 'package:dicebear_styles/fun_emoji.dart';
import 'package:dicebear_styles/pixelbot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../features/profile/domain/avatar_options.dart';

/// Renderiza un avatar DiceBear para un `avatarId`, con el estilo que le
/// corresponda según la categoría de la opción (`bottts-neutral`, `critters`,
/// `pixelbot`, `fun_emoji`).
///
/// El SVG es determinista (opciones de cada opción), así que todos los
/// clientes dibujan el mismo avatar para el mismo id. Cada estilo se parsea
/// una sola vez (cacheado por `styleId`) y el SVG de cada opción se cachea
/// por `avatarId`.
class AvatarIcon extends StatelessWidget {
  const AvatarIcon({
    super.key,
    required this.avatarId,
    this.size = 40,
    this.fit = BoxFit.contain,
  });

  /// Id persistido de la opción de avatar (`null` → fallback).
  final String? avatarId;

  /// Lado del cuadrado que ocupa el avatar.
  final double size;

  final BoxFit fit;

  static final Map<String, Style> _styles = {
    AvatarCategory.robots.styleId: Style.parse(botttsNeutral),
    AvatarCategory.criaturas.styleId: Style.parse(critters),
    AvatarCategory.pixel.styleId: Style.parse(pixelbot),
    AvatarCategory.emojis.styleId: Style.parse(funEmoji),
  };

  static final Map<String, String> _svgCache = {};

  /// Cuadros ya construidos por `avatarId`: evita re-parsear el XML del SVG
  /// en cada rebuild (el parseo genera MBs de basura y tormentas de GC en
  /// pantallas con muchos avatares como los podios).
  static final Map<String, Widget> _pictureCache = {};

  static bool _warmedUp = false;

  /// Pre-genera fuera del primer `build` de Perfil lo más pesado: el
  /// `Style.parse` (JSON enorme por estilo) + el SVG del avatar por defecto.
  /// Llamar una vez desde Home post-frame; es fire-and-forget y no bloquea.
  static void warmup() {
    if (_warmedUp) return;
    _warmedUp = true;
    try {
      final option = avatarOptionFor('default');
      final style = _styles[option.category.styleId]!;
      _svgCache.putIfAbsent(
        option.id,
        () => Avatar(style, {...option.options}).svg,
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final key = '$avatarId:$size:${fit.index}';
    final cached = _pictureCache[key];
    if (cached != null) return cached;

    final option = avatarOptionFor(avatarId);
    final style = _styles[option.category.styleId]!;
    final svg = _svgCache.putIfAbsent(
      option.id,
      () => Avatar(style, {...option.options}).svg,
    );

    final picture = SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(svg, fit: fit),
    );
    // Cache acotado: ~40 avatares × pocos tamaños.
    if (_pictureCache.length > 200) _pictureCache.clear();
    return _pictureCache[key] = picture;
  }
}
