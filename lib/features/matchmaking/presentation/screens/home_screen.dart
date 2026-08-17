import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/game_mode.dart';
import '../widgets/greeting_box.dart';
import '../widgets/mode_card.dart';

/// Tab Home del shell (fiel a `home/code.html`).
///
/// Saludo en caja brutalista + grid de modos (Contrarreloj / Duelo) con
/// iconos de 80px, badges y sombras duras. Al pulsar una tarjeta se va a
/// `/room-entry` con el modo elegido como `extra`. El fondo dot-grid y la
/// top bar los aporta el `AppShell`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Column(
                  children: [
                    GreetingBox(name: user?.displayName ?? context.l10n.matchmakingHomeGreeting),
                    const SizedBox(height: 24),
                    if (wide)
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: ModeCard(mode: GameMode.sprint)),
                          SizedBox(width: 24),
                          Expanded(child: ModeCard(mode: GameMode.duel)),
                        ],
                      )
                    else ...[
                      const ModeCard(mode: GameMode.sprint),
                      const SizedBox(height: 24),
                      const ModeCard(mode: GameMode.duel),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
