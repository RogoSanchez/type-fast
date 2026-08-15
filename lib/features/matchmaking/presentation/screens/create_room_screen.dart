import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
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

  bool _loadingSettings = false;

  bool get _isEditing => widget.editingRoomId != null;

  /// En modo edición el modo se conoce al precargar la sala; usamos la room.
  GameMode get _mode => widget.mode ?? GameMode.sprint;

  bool get _isDuel => _mode == GameMode.duel;

  Color get _accent =>
      _isDuel ? AppColors.secondary : AppColors.primaryContainer;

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

  /// Precarga los ajustes actuales de la sala en modo edición.
  void _loadRoomSettings() {
    final roomId = widget.editingRoomId!;
    setState(() => _loadingSettings = true);

    ref.listen<AsyncValue<Room?>>(roomStreamProvider(roomId), (prev, next) {
      final room = next.value;
      if (room == null) return;
      if (!mounted || room.id != roomId) return;

      setState(() {
        _loadingSettings = false;
        _timerSeconds = _nearestTimerOption(room.timerSeconds);
        _maxPlayers = room.maxPlayers;
        _visibility = room.visibility;
        _direction = room.direction;
        _category = room.category;
      });
      _loadCategories(room.direction);
    });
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

  Future<void> _createRoom() async {
    await ref.read(roomControllerProvider.notifier).createRoom(
          _mode,
          maxPlayers: _maxPlayers,
          timerSeconds: _timerSeconds,
          visibility: _visibility,
          direction: _isDuel ? _direction : null,
          category: _isDuel ? _category : null,
        );
  }

  Future<void> _saveSettings() async {
    await ref.read(roomControllerProvider.notifier).updateSettings(
          maxPlayers: _maxPlayers,
          timerSeconds: _timerSeconds,
          visibility: _visibility,
          direction: _isDuel ? _direction : null,
          category: _isDuel ? _category : null,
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
        title: Text(_isEditing ? 'Editar sala' : 'Crear sala'),
      ),
      body: NeoBackground(
        mode: NeoBgMode.dots,
        spacing: 16,
        color: AppColors.surfaceVariant,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                NeoModeHeader(
                  isDuel: _isDuel,
                  title: _isDuel ? 'Duelo traducción' : 'Sprint',
                  description: _isDuel
                      ? 'Mira la palabra y escribe su traducción al idioma contrario.'
                      : 'Completa el máximo de palabras en un minuto.',
                ),
                const SizedBox(height: 20),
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
                            OptionData(
                              value: n,
                              label: '$n', // '2' … '8'
                            ),
                        ],
                        selected: _maxPlayers,
                        onSelected: (v) => setState(() => _maxPlayers = v),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'SALAS DE 2 A 8 JUGADORES EN LA MISMA PARTIDA',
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
                  title: 'Tiempo de partida',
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
                      options: const [
                        OptionData(
                          value: TranslationDirection.esToEn,
                          label: 'ES → EN',
                        ),
                        OptionData(
                          value: TranslationDirection.enToEs,
                          label: 'EN → ES',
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
                    title: 'Categoría',
                    child: _categories.isEmpty
                        ? const Text(
                            'CARGANDO CATEGORÍAS…',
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
                              const OptionData(value: '', label: 'Todas'),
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
                  title: 'Visibilidad',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OptionRow<RoomVisibility>(
                        accent: _accent,
                        accentForeground: _accentForeground,
                        options: const [
                          OptionData(
                            value: RoomVisibility.private,
                            icon: Icons.lock_outline,
                            label: 'Privada',
                          ),
                          OptionData(
                            value: RoomVisibility.public,
                            icon: Icons.public,
                            label: 'Pública',
                          ),
                        ],
                        selected: _visibility,
                        onSelected: (v) =>
                            setState(() => _visibility = v),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'LAS SALAS PRIVADAS SOLO SE ABREN CON EL CÓDIGO DE 4 CARACTERES',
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
                const SizedBox(height: 24),
                NeoButton(
                  label: busy
                      ? (_isEditing ? 'Guardando…' : 'Creando sala…')
                      : (_isEditing ? 'Guardar cambios' : 'Crear sala'),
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
      ),
    );
  }
}
