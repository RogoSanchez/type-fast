import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../features/matchmaking/domain/entities/game_mode.dart';
import '../../application/offline_providers.dart';

/// Entrada del modo offline LAN: nombre + modo + crear/buscar.
class OfflineEntryScreen extends ConsumerStatefulWidget {
  const OfflineEntryScreen({super.key});

  @override
  ConsumerState<OfflineEntryScreen> createState() => _OfflineEntryScreenState();
}

class _OfflineEntryScreenState extends ConsumerState<OfflineEntryScreen> {
  GameMode _mode = GameMode.sprint;
  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-cargar nombre guardado: provider o Hive (deviceIdentity)
    final saved = ref.read(lanDisplayNameProvider);
    if (saved.isNotEmpty) {
      _nameCtrl.text = saved;
    } else {
      // Cargar async desde Hive para prefill
      ref.read(deviceIdentityProvider.future).then((id) {
        if (mounted && _nameCtrl.text.isEmpty && id.displayName.isNotEmpty) {
          _nameCtrl.text = id.displayName;
          ref.read(lanDisplayNameProvider.notifier).state = id.displayName;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  /// Actualiza el nombre en memoria (efectivo de inmediato para hostear o
  /// unirse) y agenda su persistencia en Hive con debounce, para no escribir
  /// en disco en cada tecla.
  void _saveName() {
    final name = _nameCtrl.text.trim();
    ref.read(lanDisplayNameProvider.notifier).state = name;
    ref.read(offlineProfileControllerProvider.notifier).updateDisplayNameDebounced(name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MODO SIN CONEXIÓN'),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 4,
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  NeoBox(
                    color: AppColors.surfaceContainer,
                    offset: 4,
                    borderWidth: 4,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TU NOMBRE',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        NeoBox(
                          color: AppColors.surface,
                          offset: 2,
                          borderWidth: 3,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: TextField(
                            controller: _nameCtrl,
                            onChanged: (_) => _saveName(),
                            maxLength: 20,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Escribe tu nombre…',
                              hintStyle: TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 16,
                                color: AppColors.outline,
                              ),
                              border: InputBorder.none,
                              counterText: '',
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Crea una sala o únete a otra en tu misma red WiFi.',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionLabel('ELIGE EL MODO'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _ModeChoice(mode: GameMode.sprint, selected: _mode == GameMode.sprint, onTap: () => setState(() => _mode = GameMode.sprint))),
                      const SizedBox(width: 8),
                      Expanded(child: _ModeChoice(mode: GameMode.duel, selected: _mode == GameMode.duel, onTap: () => setState(() => _mode = GameMode.duel))),
                      const SizedBox(width: 8),
                      Expanded(child: _ModeChoice(mode: GameMode.basta, selected: _mode == GameMode.basta, onTap: () => setState(() => _mode = GameMode.basta))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  NeoButton(
                    label: 'CREAR SALA',
                    icon: Icons.add,
                    expand: true,
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.onPrimaryContainer,
                    onPressed: () {
                      _saveName();
                      context.push('/offline/create', extra: _mode);
                    },
                  ),
                  const SizedBox(height: 12),
                  NeoButton(
                    label: 'BUSCAR EN LA RED',
                    icon: Icons.wifi_find,
                    expand: true,
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.onSurface,
                    onPressed: () {
                      _saveName();
                      context.push('/offline/discover', extra: _mode);
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
        color: AppColors.onSurface,
      ),
    );
  }
}

class _ModeChoice extends StatelessWidget {
  const _ModeChoice({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final GameMode mode;
  final bool selected;
  final VoidCallback onTap;

  Color get _accent => switch (mode) {
        GameMode.duel => AppColors.secondary,
        GameMode.basta => AppColors.idle,
        GameMode.sprint => AppColors.primaryContainer,
      };

  String get _label => switch (mode) {
        GameMode.duel => 'DUELO',
        GameMode.basta => 'BASTA',
        GameMode.sprint => 'SPRINT',
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeoBox(
        color: selected ? _accent : AppColors.surface,
        offset: selected ? 4 : 0,
        borderWidth: 4,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        alignment: Alignment.center,
        child: Text(
          _label,
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: selected ? AppColors.onSurface : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}