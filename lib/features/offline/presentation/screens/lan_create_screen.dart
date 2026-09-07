import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../features/basta/application/basta_defaults.dart';
import '../../../../features/matchmaking/application/dictionary_categories.dart';
import '../../../../features/matchmaking/application/room_config.dart';
import '../../../../features/matchmaking/application/room_config_controller.dart';
import '../../../../features/matchmaking/domain/entities/game_mode.dart';
import '../../../../features/matchmaking/presentation/widgets/option_row.dart';
import '../../../../features/matchmaking/presentation/widgets/setting_box.dart';
import '../../application/offline_room_controller.dart';
import '../../data/networking/lan_permissions.dart';

/// Configuración y hosteo de una sala LAN.
///
/// Reutiliza los mismos widgets de configuración que la creación de salas
/// online (`SettingBox` + `OptionRow`) y muestra los ajustes propios de cada
/// modo (duelo: dirección + categoría; basta: rondas + categorías), sin la
/// opción pública/privada: en la LAN toda sala se anuncia por mDNS y se
/// descubre en la red local.
class LanCreateScreen extends ConsumerStatefulWidget {
  const LanCreateScreen({super.key, this.mode});

  final GameMode? mode;

  @override
  ConsumerState<LanCreateScreen> createState() => _LanCreateScreenState();
}

class _LanCreateScreenState extends ConsumerState<LanCreateScreen> {
  final TextEditingController _newCategoryCtrl = TextEditingController();

  /// El editor LAN es el mismo que el online: solo cambian las opciones de
  /// tiempo y que aquí no hay pública/privada. Las categorías por defecto del
  /// basta NO son localizadas en LAN (esta pantalla no usa `l10n`).
  late final RoomConfigKey _key = RoomConfigKey(
    transport: RoomConfigTransport.lan,
    mode: widget.mode ?? GameMode.sprint,
    bastaDefaults: kDefaultBastaCategories,
  );

  RoomConfigController get _config =>
      ref.read(roomConfigControllerProvider(_key).notifier);

  GameMode get _mode => ref.read(roomConfigControllerProvider(_key)).mode;

  bool get _isDuel => _mode == GameMode.duel;
  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent =>
      _isDuel ? AppColors.secondary : _isBasta ? AppColors.idle : AppColors.primaryContainer;

  Color get _accentForeground =>
      _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;

  @override
  void initState() {
    super.initState();
    ref.listenManual<OfflineRoomState>(offlineRoomControllerProvider, (prev, next) {
      if (!mounted) return;
      if (next.status == OfflineRoomStatus.hosting && next.room != null) {
        context.go('/offline/lobby');
      } else if (next.status == OfflineRoomStatus.error &&
          next.error != null &&
          prev?.status != OfflineRoomStatus.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });
  }

  /// Añade lo escrito; solo vacía el campo si la categoría entró de verdad.
  void _addCategory() {
    if (_config.addBastaCategory(_newCategoryCtrl.text)) {
      _newCategoryCtrl.clear();
    }
  }

  Future<void> _host() async {
    if (!await LanPermissions.showDisclosure(context)) return;
    if (!mounted) return;
    final outcome = await ref
        .read(offlineRoomControllerProvider.notifier)
        .hostConfigured(ref.read(roomConfigControllerProvider(_key)));

    if (outcome == LanPermissionOutcome.permissionDenied && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text(
            'Permiso de red local necesario para hostear la sala (concedido en Ajustes).',
          ),
        ));
    }
  }

  @override
  void dispose() {
    _newCategoryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(roomConfigControllerProvider(_key));
    final dictionaryCategories = cfg.isDuel
        ? (ref.watch(dictionaryCategoriesProvider(cfg.direction)).value ??
            const <String>[])
        : const <String>[];
    final hosting =
        ref.watch(offlineRoomControllerProvider.select((s) => s.status)) ==
            OfflineRoomStatus.startingHost;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('CREAR SALA LAN'),
      centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 4,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingBox(
                accent: _accent,
                accentForeground: _accentForeground,
                icon: Icons.group_outlined,
                title: 'Jugadores',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OptionRow<int>(
                      accent: _accent,
                      accentForeground: _accentForeground,
                      options: [
                        for (var n = 2; n <= 8; n++)
                          OptionData(value: n, label: '$n'),
                      ],
                      selected: cfg.maxPlayers,
                      onSelected: _config.setMaxPlayers,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'De 2 a 8 jugadores en la misma red WiFi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SettingBox(
                accent: _accent,
                accentForeground: _accentForeground,
                icon: Icons.timer_outlined,
                title: 'Tiempo por partida',
                child: OptionRow<int>(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  options: [
                    for (final t in cfg.timerOptions)
                      OptionData(value: t, label: '${t}s'),
                  ],
                  selected: cfg.timerSeconds,
                  onSelected: _config.setTimerSeconds,
                ),
              ),
              if (_isBasta) ...[
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.repeat,
                  title: 'Rondas',
                  child: OptionRow<int>(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    options: const [
                      OptionData(value: 3, label: '3'),
                      OptionData(value: 5, label: '5'),
                      OptionData(value: 10, label: '10'),
                    ],
                    selected: cfg.rounds,
                    onSelected: _config.setRounds,
                  ),
                ),
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.category_outlined,
                  title: 'Categorías',
                  child: _buildBastaCategoryEditor(cfg.bastaCategories),
                ),
              ],
              if (_isDuel) ...[
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.translate,
                  title: 'Dirección de traducción',
                  child: OptionRow<TranslationDirection>(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    options: [
                      OptionData(
                        value: TranslationDirection.esToEn,
                        label: 'ES → EN',
                      ),
                      OptionData(
                        value: TranslationDirection.enToEs,
                        label: 'EN → ES',
                      ),
                    ],
                    selected: cfg.direction,
                    onSelected: _config.setDirection,
                  ),
                ),
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.category_outlined,
                  title: 'Categoría',
                  child: dictionaryCategories.isEmpty
                      ? const Text(
                          'Cargando categorías…',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: AppColors.onSurfaceVariant,
                          ),
                        )
                      : OptionRow<String>(
                          accent: _accent,
                          accentForeground: _accentForeground,
                          options: [
                            OptionData(value: '', label: 'TODAS'),
                            for (final c in dictionaryCategories)
                              OptionData(
                                value: c,
                                label: TranslationDictionary.categoryLabel(c),
                              ),
                          ],
                          selected: cfg.category,
                          onSelected: _config.setCategory,
                        ),
                ),
              ],
              const SizedBox(height: 24),
              NeoButton(
                label: hosting ? 'CREANDO…' : 'HOSTEAR SALA',
                icon: Icons.wifi_tethering,
                expand: true,
                backgroundColor: _accent,
                foregroundColor: _accentForeground,
                onPressed: hosting ? null : _host,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Editor de categorías del modo basta (misma mecánica que online: botón "−"
  /// para quitar, campo + botón "+" para añadir una personalizada).
  Widget _buildBastaCategoryEditor(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in categories)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.only(left: 12, top: 6, bottom: 6, right: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border.all(color: AppColors.stroke, width: 2),
            ),
            child: Row(
              children: [
                Icon(Icons.tag, size: 16, color: _accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    category.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _config.removeBastaCategory(category),
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _accent,
                      border: Border.all(color: AppColors.stroke, width: 2),
                    ),
                    child: Icon(Icons.remove, size: 16, color: _accentForeground),
                  ),
                ),
              ],
            ),
          ),
        if (categories.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Añade al menos una categoría para la ronda.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _newCategoryCtrl,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addCategory(),
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
                decoration: const InputDecoration(
                  hintText: 'Nueva categoría…',
                  hintStyle: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.outline,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.stroke, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.stroke, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _addCategory,
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _accent,
                  border: Border.all(color: AppColors.stroke, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Icon(Icons.add, size: 24, color: _accentForeground),
              ),
            ),
          ],
        ),
      ],
    );
  }
}