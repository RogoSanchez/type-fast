import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../ads/ad_config.dart';
import '../providers.dart';
import '../theme/app_colors.dart';
import 'neo_button.dart';

/// Botón para ver un anuncio recompensado a cambio de monedas.
///
/// Solo presentación: quién cobra, cuánto y si el anuncio se completó lo
/// resuelve `CoinsController`.
class WatchAdCoinsButton extends ConsumerStatefulWidget {
  const WatchAdCoinsButton({super.key, this.expand = false});

  final bool expand;

  @override
  ConsumerState<WatchAdCoinsButton> createState() => _WatchAdCoinsButtonState();
}

class _WatchAdCoinsButtonState extends ConsumerState<WatchAdCoinsButton> {
  bool _showing = false;

  Future<void> _onPressed() async {
    setState(() => _showing = true);
    final earned = await ref.read(coinsControllerProvider).watchAdForCoins();

    if (!mounted) return;
    setState(() => _showing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earned
              ? context.l10n.watchAdRewardEarned(AdConfig.kRewardedAdCoins)
              : context.l10n.watchAdNotReady,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NeoButton(
      label: context.l10n.watchAdForCoins(AdConfig.kRewardedAdCoins),
      icon: Icons.play_circle_fill,
      backgroundColor: AppColors.tertiary,
      expand: widget.expand,
      fontSize: 14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onPressed: _showing ? null : _onPressed,
    );
  }
}
