import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/domain/entities/match.dart';

/// Vigila la partida en vivo y, cuando el HOST se desconecta a mitad de la
/// partida (Camino A aplicado al `activeMatches`), oculta el juego y muestra
/// un aviso "HOST SE DESCONECTÓ" con cuenta atrás. Al vencer el plazo (o
/// pulsar el botón) abandona la partida y vuelve al menú.
///
/// Solo actúa en partidas online para jugadores que NO son el host: [enabled]
/// debe ir a `false` en la práctica (no hay rivales ni host en red).
class HostDisconnectGuard extends ConsumerStatefulWidget {
  const HostDisconnectGuard({
    super.key,
    required this.enabled,
    required this.child,
  });

  /// `false` en práctica local (no existe match online ni host).
  final bool enabled;

  /// Contenido del juego que se oculta mientras el host está desconectado.
  final Widget child;

  @override
  ConsumerState<HostDisconnectGuard> createState() =>
      _HostDisconnectGuardState();
}

class _HostDisconnectGuardState extends ConsumerState<HostDisconnectGuard> {
  /// Gracia para esperar una reconexión breve del host a mitad de partida.
  static const _grace = Duration(seconds: 15);

  Timer? _timer;

  /// Instante en el que se detectó la desconexión del host (para el countdown).
  DateTime? _disconnectedAt;

  bool _leaving = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// `true` cuando el host está desconectado y el jugador actual NO es host.
  bool _hostDisconnected(Match? match, String? myUid) {
    if (!widget.enabled || match == null || match.isFinished) return false;
    if (match.hostId.isEmpty || match.hostId == myUid) return false;
    return match.hostDisconnectedAt != null;
  }

  void _startCountdown() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_disconnectedAt != null &&
          DateTime.now().difference(_disconnectedAt!) >= _grace) {
        _timer?.cancel();
        _leave();
        return;
      }
      setState(() {}); // refresca el countdown
    });
  }

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    _timer?.cancel();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    final match = ref.watch(activeMatchProvider).value;
    final myUid = ref.watch(currentUserProvider).value?.id;

    if (!_hostDisconnected(match, myUid)) {
      // Host conectado: nada que avisar.
      if (_timer != null) {
        _timer?.cancel();
        _timer = null;
      }
      _disconnectedAt = null;
      return widget.child;
    }

    // Host desconectado: anunciarlo con cuenta atrás.
    _disconnectedAt ??= DateTime.now();
    _startCountdown();
    final elapsed = DateTime.now().difference(_disconnectedAt!).inSeconds;
    final remaining = (_grace.inSeconds - elapsed).clamp(0, _grace.inSeconds);

    return Stack(
      children: [
        widget.child,
        Positioned.fill(child: _buildOverlay(context, remaining)),
      ],
    );
  }

  Widget _buildOverlay(BuildContext context, int remaining) {
    return Material(
      color: AppColors.background.withValues(alpha: 0.96),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 52,
                  color: AppColors.secondary,
                ),
                const SizedBox(height: 20),
                Text(
                  context.l10n.hostDisconnected,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.hostDisconnectedMessage(remaining),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                NeoButton(
                  label: context.l10n.lobbyBackToHome,
                  icon: Icons.home_outlined,
                  expand: true,
                  onPressed: _leave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}