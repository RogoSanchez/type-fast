import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../../basta/application/basta_defaults.dart';
import '../../application/dictionary_categories.dart';
import '../../application/room_config.dart';
import '../../application/room_config_controller.dart';
import '../../application/room_controller.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/room_visibility.dart';
import '../widgets/option_row.dart';
import '../widgets/setting_box.dart';

/// Configuración de una sala (T9): crearla nueva (`/room-entry/create`) o
/// editar los ajustes de una existente (`/lobby/:roomId/edit`, solo host).
///
/// En modo creación recibe el [GameMode] por `extra`; al crear con éxito el
/// [RoomController] pasa a `inLobby` y la pantalla navega a `/lobby/:roomId`.
/// En modo edición recibe el id de la sala y precarga sus ajustes desde
/// `roomStreamProvider`; al guardar llama a `RoomController.updateSettings`
/// y vuelve al lobby.
class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key, this.mode, this.editingRoomId});

  final GameMode? mode;

  /// Id de la sala a editar. Si es distinto de `null` la pantalla funciona en
  /// modo edición (precarga ajustes y guarda en vez de crear).
  final String? editingRoomId;

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  final TextEditingController _newCategoryCtrl = TextEditingController();

  bool get _isEditing => widget.editingRoomId != null;

  /// Clave del editor. En creación el modo llega por ruta; en edición se
  /// desconoce hasta que carga la sala (`/lobby/:roomId/edit` no pasa `mode`),
  /// así que arranca en sprint y el controller lo corrige con la sala.
  late RoomConfigKey _key;

  RoomConfigController get _config =>
      ref.read(roomConfigControllerProvider(_key).notifier);

  /// Modo efectivo: en edición lo fija la sala al cargar.
  GameMode get _mode => ref.read(roomConfigControllerProvider(_key)).mode;

  bool get _isDuel => _mode == GameMode.duel;
  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent => _isDuel
      ? AppColors.secondary
      : _isBasta
      ? AppColors.idle
      : AppColors.primaryContainer;

  Color get _accentForeground =>
      _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;

  @override
  void initState() {
    super.initState();

    ref.listenManual<RoomState>(roomControllerProvider, (prev, next) {
      if (!mounted) return;
      if (next.status == RoomStatus.inLobby && next.room != null) {
        context.go('/lobby/${next.room!.id}');
      } else if (next.status == RoomStatus.error &&
          next.error != null &&
          prev?.status != RoomStatus.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });
  }

  /// Añade lo escrito al editor de basta; solo vacía el campo si la categoría
  /// entró de verdad (si estaba duplicada, no se pierde lo tecleado).
  void _addCategory() {
    if (_config.addBastaCategory(_newCategoryCtrl.text)) {
      _newCategoryCtrl.clear();
    }
  }

  /// Editor dinámico de categorías del modo basta: cada categoría se muestra
  /// con un botón "−" para quitarla, y un campo con botón "+" permite añadir
  /// categorías personalizadas.
  Widget _buildBastaCategoryEditor(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in categories)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.only(
              left: 12,
              top: 6,
              bottom: 6,
              right: 6,
            ),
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
                    child: Icon(
                      Icons.remove,
                      size: 16,
                      color: _accentForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (categories.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              context.l10n.createRoomEmptyCategoriesHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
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
                decoration: InputDecoration(
                  hintText: context.l10n.createRoomCategoryHint,
                  hintStyle: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.outline,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: const BorderSide(
                      color: AppColors.stroke,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: const BorderSide(
                      color: AppColors.stroke,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: _accent, width: 3),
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

  @override
  void dispose() {
    _newCategoryCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `context.l10n` no es accesible en initState: la clave, que lleva las
    // categorías por defecto localizadas del basta, se arma aquí.
    _key = RoomConfigKey(
      transport: RoomConfigTransport.online,
      mode: widget.mode ?? GameMode.sprint,
      editingRoomId: widget.editingRoomId,
      bastaDefaults: defaultBastaCategories(context.l10n),
    );
  }

  /// Crea la sala o guarda los ajustes; al guardar vuelve al lobby (al crear
  /// navega el listener de `roomControllerProvider`).
  Future<void> _submit() async {
    await _config.submit();
    if (_isEditing && mounted) context.go('/lobby/${widget.editingRoomId}');
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(roomConfigControllerProvider(_key));
    // Categorías del diccionario (selector del duelo); las del basta son las
    // del propio editor.
    final dictionaryCategories = cfg.isDuel
        ? (ref.watch(dictionaryCategoriesProvider(cfg.direction)).value ??
            const <String>[])
        : const <String>[];

    final creating =
        ref.watch(roomControllerProvider.select((s) => s.status)) ==
        RoomStatus.creating;

    final busy = creating || cfg.loading;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 4,
        title: Text(
          _isEditing
              ? context.l10n.createRoomEditTitle
              : context.l10n.createRoomCreateTitle,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // NeoModeHeader(
              //   isDuel: _isDuel,
              //   title: _isDuel ? 'Duelo traducción' : 'Sprint',
              //   description: _isDuel
              //       ? 'Mira la palabra y escribe su traducción al idioma contrario.'
              //       : 'Completa el máximo de palabras en un minuto.',
              // ),
              SettingBox(
                accent: _accent,
                accentForeground: _accentForeground,
                icon: Icons.group_outlined,
                title: context.l10n.createRoomPlayersTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OptionRow<int>(
                      accent: _accent,
                      accentForeground: _accentForeground,
                      options: [
                        for (var n = 2; n <= 8; n++)
                          OptionData(
                            value: n,
                            label: '$n', // '2' … '8'
                          ),
                      ],
                      selected: cfg.maxPlayers,
                      onSelected: _config.setMaxPlayers,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.createRoomPlayersRangeHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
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
                title: context.l10n.createRoomTimerTitle,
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
                  title: context.l10n.createRoomRoundsTitle,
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
                  title: context.l10n.createRoomCategoriesTitle,
                  child: _buildBastaCategoryEditor(cfg.bastaCategories),
                ),
              ],
              if (_isDuel) ...[
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.translate,
                  title: context.l10n.createRoomDirectionTitle,
                  child: OptionRow<TranslationDirection>(
                    accent: _accent,
                    accentForeground: _accentForeground,
                    options: [
                      OptionData(
                        value: TranslationDirection.esToEn,
                        label: context.l10n.createRoomDirectionEsToEn,
                      ),
                      OptionData(
                        value: TranslationDirection.enToEs,
                        label: context.l10n.createRoomDirectionEnToEs,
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
                  title: context.l10n.createRoomCategoryTitle,
                  child: dictionaryCategories.isEmpty
                      ? Text(
                          context.l10n.createRoomLoadingCategories,
                          style: const TextStyle(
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
                            OptionData(
                              value: '',
                              label: context.l10n.createRoomCategoryAll,
                            ),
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
              const SizedBox(height: 16),
              SettingBox(
                accent: _accent,
                accentForeground: _accentForeground,
                icon: Icons.visibility_outlined,
                title: context.l10n.createRoomVisibilityTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OptionRow<RoomVisibility>(
                      accent: _accent,
                      accentForeground: _accentForeground,
                      options: [
                        OptionData(
                          value: RoomVisibility.private,
                          icon: Icons.lock_outline,
                          label: context.l10n.createRoomVisibilityPrivate,
                        ),
                        OptionData(
                          value: RoomVisibility.public,
                          icon: Icons.public,
                          label: context.l10n.createRoomVisibilityPublic,
                        ),
                      ],
                      selected: cfg.visibility,
                      onSelected: _config.setVisibility,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.createRoomVisibilityPrivateHint,
                      style: const TextStyle(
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
              const SizedBox(height: 24),
              NeoButton(
                label: busy
                    ? (_isEditing
                          ? context.l10n.createRoomSaving
                          : context.l10n.createRoomCreating)
                    : (_isEditing
                          ? context.l10n.createRoomSaveChanges
                          : context.l10n.createRoomCreateTitle),
                icon: _isEditing ? Icons.check : Icons.add,
                expand: true,
                backgroundColor: _accent,
                foregroundColor: _accentForeground,
                onPressed: busy ? null : _submit,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
