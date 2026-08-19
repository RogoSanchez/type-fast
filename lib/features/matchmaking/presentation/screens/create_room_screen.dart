import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../../basta/application/basta_defaults.dart';
import '../../application/room_controller.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/room.dart';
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
  /// Opciones de duración de la partida: rango sensato de 30 a 120 s
  /// (plan §T9). El valor inicial se deriva de `GameMode.defaultDuration`
  /// y se ajusta a la opción más cercana (el duel por defecto es 20 s, así
  /// que cae al mínimo de 30 s; el sprint usa su 60 s nativo).
  static const _timerOptions = [30, 60, 90, 120];

  late int _timerSeconds;
  int _maxPlayers = 2;
  RoomVisibility _visibility = RoomVisibility.public;

  /// Configuración del modo duelo (dirección del diccionario + categoría).
  TranslationDirection _direction = TranslationDirection.esToEn;
  String _category = ''; // '' = todas las categorías
  List<String> _categories = const [];

  /// Configuración del modo basta.
  int _rounds = 5;
  final TextEditingController _newCategoryCtrl = TextEditingController();

  bool _loadingSettings = false;
  bool _bastaSeeded = false;

  bool get _isEditing => widget.editingRoomId != null;

  /// En modo edición el modo se conoce al precargar la sala; usamos la room
  /// recién cargada (la ruta `/lobby/:roomId/edit` no pasa `mode`).
  GameMode _loadedMode = GameMode.sprint;
  GameMode get _mode => widget.mode ?? _loadedMode;

  bool get _isDuel => _mode == GameMode.duel;
  bool get _isBasta => _mode == GameMode.basta;

  Color get _accent =>
      _isDuel ? AppColors.secondary : _isBasta ? AppColors.idle: AppColors.primaryContainer;

  Color get _accentForeground =>
      _isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;

  @override
  void initState() {
    super.initState();
    _timerSeconds = _nearestTimerOption(_mode.defaultDuration);

    if (_isEditing) {
      _loadRoomSettings();
    } else if (_isDuel) {
      // Carga las categorías disponibles del diccionario de forma dinámica.
      _loadCategories(_direction);
    }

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

  /// Aplica los campos de una sala al editor de ajustes.
  ///
  /// Se separa de la carga para poder usarla tanto con el valor cacheado
  /// (`ref.read`) como con cada emisión en vivo (`ref.listenManual`).
  void _applyRoom(Room room) {
    if (!mounted || room.id != widget.editingRoomId) return;

    setState(() {
      _loadingSettings = false;
      _loadedMode = room.mode;
      _timerSeconds = _nearestTimerOption(room.timerSeconds);
      _maxPlayers = room.maxPlayers;
      _visibility = room.visibility;
      _direction = room.direction;
      _category = room.category;
      if (room.mode == GameMode.basta) {
        _rounds = room.rounds;
        _categories = room.categories.isNotEmpty
            ? List.of(room.categories)
            : defaultBastaCategories(context.l10n);
      }
    });
    // Las categorías del diccionario solo aplican al modo duelo.
    if (room.mode != GameMode.basta) {
      _loadCategories(room.direction);
    }
  }

  /// Precarga los ajustes actuales de la sala en modo edición.
  void _loadRoomSettings() {
    final roomId = widget.editingRoomId!;

    // Si el stream ya tiene la sala cacheada (el lobby la estaba viendo), la
    // aplicamos de inmediato. `ref.listenManual` NO entrega el valor actual,
    // solo futuras emisiones: sin este `read` el modo quedaba en `sprint`
    // para siempre y nunca se mostraban los ajustes del modo basta.
    final cached = ref.read(roomStreamProvider(roomId)).value;
    if (cached != null) {
      _applyRoom(cached);
    } else {
      setState(() => _loadingSettings = true);
    }

    ref.listenManual<AsyncValue<Room?>>(
      roomStreamProvider(roomId),
      (prev, next) {
        final room = next.value;
        if (room == null) return;
        _applyRoom(room);
      },
    );
  }

  Future<void> _loadCategories(TranslationDirection direction) async {
    TranslationDictionary()
        .categoryNames(direction)
        .then((names) {
          if (mounted && names.isNotEmpty) {
            setState(() => _categories = names);
          }
        })
        .catchError((_) {});
  }

  /// Devuelve la opción de duración más cercana a [duration].
  static int _nearestTimerOption(int duration) => _timerOptions.reduce(
        (a, b) => (a - duration).abs() <= (b - duration).abs() ? a : b,
      );

  /// Añade la categoría escrita al editor de basta (si no es vacía ni duplicada).
  void _addCategory() {
    final name = _newCategoryCtrl.text.trim();
    if (name.isEmpty || _categories.contains(name)) return;
    setState(() {
      _categories = [..._categories, name];
      _newCategoryCtrl.clear();
    });
  }

  /// Quita una categoría del editor de basta.
  void _removeCategory(String category) {
    setState(() {
      _categories = _categories.where((c) => c != category).toList();
    });
  }

  /// Editor dinámico de categorías del modo basta: cada categoría se muestra
  /// con un botón "−" para quitarla, y un campo con botón "+" permite añadir
  /// categorías personalizadas.
  Widget _buildBastaCategoryEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in _categories)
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
                  onTap: () => _removeCategory(category),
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
        if (_categories.isEmpty)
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
    // `context.l10n` no es accesible en initState; sembramos las categorías
    // por defecto localizadas del modo basta aquí (solo en modo crear).
    if (!_isEditing && _isBasta && !_bastaSeeded) {
      _bastaSeeded = true;
      _categories = defaultBastaCategories(context.l10n);
    }
  }

  Future<void> _createRoom() async {
    await ref.read(roomControllerProvider.notifier).createRoom(
          _mode,
          maxPlayers: _maxPlayers,
          timerSeconds: _timerSeconds,
          visibility: _visibility,
          direction: _isDuel ? _direction : null,
          category: _isDuel ? _category : null,
          rounds: _isBasta ? _rounds : null,
          categories:
              (_isBasta && _categories.isNotEmpty) ? _categories : null,
        );
  }

  Future<void> _saveSettings() async {
    await ref.read(roomControllerProvider.notifier).updateSettings(
          maxPlayers: _maxPlayers,
          timerSeconds: _timerSeconds,
          visibility: _visibility,
          direction: _isDuel ? _direction : null,
          category: _isDuel ? _category : null,
          rounds: _isBasta ? _rounds : null,
          categories:
              (_isBasta && _categories.isNotEmpty) ? _categories : null,
        );
    if (mounted) context.go('/lobby/${widget.editingRoomId}');
  }

  @override
  Widget build(BuildContext context) {
    final creating =
        ref.watch(roomControllerProvider.select((s) => s.status)) ==
            RoomStatus.creating;

    final busy = creating || _loadingSettings;

    return Scaffold(
      appBar: AppBar(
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
                      selected: _maxPlayers,
                      onSelected: (v) => setState(() => _maxPlayers = v),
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
                    for (final t in _timerOptions)
                      OptionData(value: t, label: '${t}s'),
                  ],
                  selected: _timerSeconds,
                  onSelected: (v) => setState(() => _timerSeconds = v),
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
                    selected: _rounds,
                    onSelected: (v) => setState(() => _rounds = v),
                  ),
                ),
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.category_outlined,
                  title: context.l10n.createRoomCategoriesTitle,
                  child: _buildBastaCategoryEditor(),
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
                    selected: _direction,
                    onSelected: (v) {
                      setState(() => _direction = v);
                      _loadCategories(v);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SettingBox(
                  accent: _accent,
                  accentForeground: _accentForeground,
                  icon: Icons.category_outlined,
                  title: context.l10n.createRoomCategoryTitle,
                  child: _categories.isEmpty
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
                            for (final c in _categories)
                              OptionData(
                                value: c,
                                label:
                                    TranslationDictionary.categoryLabel(c),
                              ),
                          ],
                          selected: _category,
                          onSelected: (v) =>
                              setState(() => _category = v),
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
                      selected: _visibility,
                      onSelected: (v) =>
                          setState(() => _visibility = v),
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
                onPressed:
                    busy ? null : (_isEditing ? _saveSettings : _createRoom),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
