import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/features/offline/presentation/widgets/lan_result_header.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../application/lan_result_view.dart';
import '../../application/offline_room_controller.dart';
import '../widgets/lan_podium_row.dart';
import '../widgets/lan_winner_hero.dart';

/// Podio LAN offline con la estética de `code.html`: header + hero del
/// ganador + lista 1º-N + JUGAR DE NUEVO + VOLVER.
///
/// Composición delgada: el podio ya viene decodificado y ordenado de
/// `lanResultViewProvider`. Intactos: navegación a `/offline/game` en nuevo
/// kickoff, interstitial, fallback sin resultado, `reset` + `go('/offline')`
/// y JUGAR DE NUEVO → `/offline/lobby`.
///
/// Si el host pulsa "JUGAR DE NUEVO" (nuevo kickoff), navega a la partida
/// nueva en lugar de quedarse en el podio.
class LanResultScreen extends ConsumerStatefulWidget {
  const LanResultScreen({super.key});

  @override
  ConsumerState<LanResultScreen> createState() => _LanResultScreenState();
}

class _LanResultScreenState extends ConsumerState<LanResultScreen> {
  bool _navigatedToGame = false;
  bool _adTriggered = false;
  @override
  Widget build(BuildContext context) {
    // Selects en vez del estado entero: `OfflineRoomState` no tiene `==` y
    // cada emisión reconstruiría la pantalla (re-parseando SVGs). Así solo
    // se reconstruye cuando cambia lo que esta pantalla consume.
    final status =
        ref.watch(offlineRoomControllerProvider.select((s) => s.status));
    final matchSession = ref
        .watch(offlineRoomControllerProvider.select((s) => s.matchSession));
    final result =
        ref.watch(offlineRoomControllerProvider.select((s) => s.gameResult));

    // El host inició una partida nueva → ir al juego (JUGAR DE NUEVO).
    if (status == OfflineRoomStatus.starting &&
        matchSession != null &&
        !_navigatedToGame) {
      _navigatedToGame = true;
      Future.microtask(() {
        if (context.mounted) context.go('/offline/game');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (result == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Sin resultado', style: TextStyle(fontFamily: 'JetBrains Mono', fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            NeoButton(label: 'VOLVER', icon: Icons.home, onPressed: () => context.go('/offline')),
          ]),
        ),
      );
    }

    if (!_adTriggered) {
      _adTriggered = true;
      Future.microtask(
        () => ref.read(interstitialAdControllerProvider).showIfDue(),
      );
    }

    // El mensaje crudo del host ya viene decodificado y ordenado.
    final view = ref.watch(lanResultViewProvider)!;
    final isBasta = view.isBasta;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LanResultHeader(playerCount: view.entries.length),
                  const SizedBox(height: 12),
                  LanWinnerHero(
                    displayName: view.winnerName,
                    subtitle: isBasta
                        ? '${view.winnerScore} puntos'
                        : '${view.winnerWpm.toStringAsFixed(0)} WPM · ${view.winnerScore} palabras',
                    scoreText: '${view.winnerScore}',
                    pointsLabel: context.l10n.resultPodiumRowPoints,
                    isDraw: view.isDraw,
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < view.entries.length; i++) ...[
                    LanPodiumRow(
                      rank: i + 1,
                      entry: view.entries[i],
                      subtitle: isBasta
                          ? null
                          : '${view.entries[i].wpm.toStringAsFixed(0)} WPM · ${view.entries[i].errors} errores',
                    ),
                    if (i < view.entries.length - 1)
                      const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 12),
                  NeoButton(
                    label: 'JUGAR DE NUEVO',
                    icon: Icons.replay,
                    expand: true,
                    backgroundColor: AppColors.tertiary,
                    foregroundColor: AppColors.stroke,
                    onPressed: () => context.go('/offline/lobby'),
                  ),
                  const SizedBox(height: 8),
                  NeoButton(
                    label: 'VOLVER AL MENÚ',
                    icon: Icons.home,
                    expand: true,
                    backgroundColor: AppColors.surfaceContainerLow,
                    foregroundColor: AppColors.primaryContainer,
                    onPressed: () async {
                      ref.read(offlineRoomControllerProvider.notifier).reset();
                      context.go('/offline');
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
