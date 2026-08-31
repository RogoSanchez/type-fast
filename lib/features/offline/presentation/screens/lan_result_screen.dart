import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_badge.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../application/lan_result_view.dart';
import '../../application/offline_room_controller.dart';

/// Podio LAN offline - muestra resultado autoritativo del host.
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
    final offline = ref.watch(offlineRoomControllerProvider);
    final result = offline.gameResult;

    // El host inició una partida nueva → ir al juego (JUGAR DE NUEVO).
    if (offline.status == OfflineRoomStatus.starting &&
        offline.matchSession != null &&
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
    final winnerName = view.isDraw
        ? view.entries
            .where((e) => e.isWinner)
            .map((e) => e.displayName)
            .join(' / ')
        : view.winnerName;

    // Colores de podio: 1º con el acento hero de la app, 2º/3º un escalón
    // más apagado, el resto en superficie neutra.
    Color rankColor(int index) => switch (index) {
          0 => AppColors.tertiary,
          1 => AppColors.secondary,
          2 => AppColors.primaryContainer,
          _ => AppColors.surfaceContainer,
        };
    Color rankForeground(int index) => index <= 2 ? Colors.white : AppColors.onSurface;
    String rankLabel(int index) => switch (index) {
          0 => '1º',
          1 => '2º',
          2 => '3º',
          _ => '${index + 1}º',
        };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeoBox(
                color: AppColors.tertiary,
                offset: 8,
                borderWidth: 4,
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Icon(
                    view.isDraw ? Icons.handshake : Icons.emoji_events,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  NeoBadge(
                    label: winnerName,
                    color: Colors.white,
                    foreground: AppColors.tertiary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                      isBasta
                          ? '${view.winnerScore} puntos'
                          : '${view.winnerScore} palabras • ${view.winnerWpm.toStringAsFixed(1)} WPM',
                      style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                ]),
              ),
              const SizedBox(height: 20),
              const NeoHeroText('Podio', fontSize: 26, color: AppColors.primaryContainer, shadow: 4),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: view.entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final entry = view.entries[i];
                    final isWinner = entry.isWinner;
                    final foreground = rankForeground(i);
                    return NeoBox(
                      color: rankColor(i),
                      offset: isWinner ? 6 : 4,
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        NeoBadge(
                          label: rankLabel(i),
                          color: Colors.white,
                          foreground: rankColor(i),
                        ),
                        const SizedBox(width: 12),
                        NeoBox(
                          width: 40,
                          height: 40,
                          color: AppColors.surface,
                          offset: 0,
                          borderWidth: 2,
                          alignment: Alignment.center,
                          child: AvatarIcon(avatarId: entry.avatarId, size: 30),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(entry.displayName, style: TextStyle(fontFamily: 'JetBrains Mono', fontWeight: FontWeight.w700, color: foreground)),
                          if (!isBasta)
                            Text('${entry.wpm} WPM · ${entry.errors} errores', style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11, color: foreground.withValues(alpha: 0.75))),
                        ])),
                        Text('${entry.score}', style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 20, fontWeight: FontWeight.w800, color: foreground)),
                      ]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              NeoButton(label: 'VOLVER AL MENÚ', icon: Icons.home, expand: true, backgroundColor: AppColors.primaryContainer, onPressed: () async {
                ref.read(offlineRoomControllerProvider.notifier).reset();
                context.go('/offline');
              }),
              const SizedBox(height: 8),
              NeoButton(label: 'JUGAR DE NUEVO', icon: Icons.replay, expand: true, onPressed: () => context.go('/offline/lobby')),
            ],
          ),
        ),
      ),
    );
  }
}
