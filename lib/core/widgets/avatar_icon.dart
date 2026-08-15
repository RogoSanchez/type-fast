import 'package:dicebear_core/dicebear_core.dart';
import 'package:dicebear_styles/bottts_neutral.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../features/profile/domain/avatar_options.dart';

/// Renderiza un avatar `bottts-neutral` de DiceBear para un `avatarId`.
///
/// El SVG es determinista (semilla + opciones de cada opción), así que todos
/// los clientes dibujan el mismo robot para el mismo id. El estilo se parsea
/// una sola vez y el SVG de cada opción se cachea.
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

  static final Style _style = Style.parse(botttsNeutral);

  static final Map<String, String> _svgCache = {};

  @override
  Widget build(BuildContext context) {
    final option = avatarOptionFor(avatarId);
    final svg = _svgCache.putIfAbsent(
      option.id,
      () => Avatar(
        _style,
        { ...option.options},
      ).svg,
    );

    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(svg, fit: fit),
    );
  }
}
