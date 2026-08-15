import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../application/feedback_controller.dart';
import '../../domain/entities/feedback_draft.dart';
import '../widgets/feedback_category_picker.dart';

/// Pantalla de feedback / reporte de un problema, con el diseño brutalista
/// **Overdrive Mono**: cabecera en [NeoBox], selector de categoría, campo
/// multilínea y botón [NeoButton]. El envío viaja a Firebase Realtime Database
/// (nodo `feedback/`) donde el desarrollador lo lee desde la consola.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _messageCtrl = TextEditingController();
  FeedbackCategory _category = FeedbackCategory.bug;
  bool _navigated = false;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  bool get _canSend =>
      _messageCtrl.text.trim().isNotEmpty &&
      ref.read(feedbackControllerProvider).status != FeedbackStatus.submitting;

  Future<void> _send() async {
    await ref.read(feedbackControllerProvider.notifier).submit(
      category: _category,
      message: _messageCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedbackControllerProvider);
    final user = ref.watch(currentUserProvider).value;

    // Un solo envío con éxito → snackbar y vuelta a Ajustes.
    ref.listen(feedbackControllerProvider, (prev, next) {
      if (_navigated) return;
      if (next.status == FeedbackStatus.success &&
          prev?.status != FeedbackStatus.success) {
        _navigated = true;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Feedback enviado. ¡Gracias!')),
          );
        context.pop();
      } else if (next.status == FeedbackStatus.error &&
          prev?.status != FeedbackStatus.error &&
          next.error != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    final userName = user?.displayName.isNotEmpty == true
        ? user!.displayName
        : 'Jugador';
    final sending = state.status == FeedbackStatus.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Enviar feedback')),
      body: NeoBackground(
        mode: NeoBgMode.dots,
        spacing: 20,
        color: AppColors.outlineVariant,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Cabecera ─────────────────────────────────────────
                    NeoBox(
                      color: AppColors.primaryContainer,
                      offset: 6,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.shadow,
                              border: Border.all(
                                color: AppColors.stroke,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.bug_report,
                              color: AppColors.primaryContainer,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'REPORTA UN PROBLEMA',
                                  style: TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'CUÉNTANOS QUÉ PASÓ Y LO REVISAMOS',
                                  style: TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Categoría ───────────────────────────────────────
                    const Text(
                      'TIPO',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FeedbackCategoryPicker(
                      selected: _category,
                      onSelected: (c) => setState(() => _category = c),
                    ),
                    const SizedBox(height: 20),

                    // ── Mensaje ─────────────────────────────────────────
                    const Text(
                      'EL PROBLEMA',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    NeoBox(
                      color: AppColors.surfaceContainer,
                      offset: 4,
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: _messageCtrl,
                        minLines: 4,
                        maxLines: 6,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          color: AppColors.onSurface,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Describe el problema…',
                          hintStyle: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 14,
                            color: AppColors.onSurfaceVariant,
                          ),
                          counterStyle: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Quién reporta ───────────────────────────────────
                    Row(
                      children: [
                        AvatarIcon(avatarId: user?.avatarId, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Reportado por: $userName',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Enviar ──────────────────────────────────────────
                    NeoButton(
                      label: sending ? 'Enviando…' : 'Enviar feedback',
                      icon: sending ? null : Icons.send,
                      expand: true,
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      onPressed:
                          _canSend && !sending ? _send : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}