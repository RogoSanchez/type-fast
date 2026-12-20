import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../audio/neo_button_sound.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Botón rectangular con borde negro de 4px y sombra dura.
///
/// Al presionar, el botón se traslada `offset`px (cubriendo su sombra) y la
/// sombra desaparece: el efecto "físico" de pulsación del neo-brutalismo.
class NeoButton extends StatefulWidget {
  const NeoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.leading,
    this.backgroundColor,
    this.foregroundColor,
    this.offset = 4,
    this.borderWidth = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    this.expand = false,
    this.fontSize = 16,
    this.danger = false,
    this.enableSound = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Widget opcional a la izquierda del label (p. ej. el logo de Google).
  final Widget? leading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double offset;
  final double borderWidth;
  final EdgeInsets padding;
  final bool expand;
  final double fontSize;
  final bool danger;
  final bool enableSound;

  /// Muestra un spinner en lugar del ícono y deshabilita el botón (útil para
  /// operaciones asíncronas como login). Requiere `onPressed != null` para
  /// conservar el color del estado activo; si es null, igualmente se marca
  /// deshabilitado.
  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;
  late String _upper;

  @override
  void initState() {
    super.initState();
    _upper = widget.label.toUpperCase();
  }

  @override
  void didUpdateWidget(NeoButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) {
      _upper = widget.label.toUpperCase();
    }
  }

  static const _baseStyle = AppTextStyles.buttonBase;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    // Si el widget se reconstruye a mitad del gesto (p. ej. el onPressed se
    // vuelve null y el GestureDetector descarta el tap), `onTapCancel` puede
    // llamarnos mientras el framework está construyendo: `setState` en ese
    // momento lanza "setState() or markNeedsBuild() called during build".
    // Diferimos el cambio al siguiente frame en ese caso.
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pressed != value) setState(() => _pressed = value);
      });
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final fill = widget.danger
        ? (widget.backgroundColor ?? AppColors.errorContainer)
        : (widget.backgroundColor ?? AppColors.primaryContainer);
    final fg = widget.danger
        ? (widget.foregroundColor ?? AppColors.onErrorContainer)
        : (widget.foregroundColor ?? AppColors.onPrimaryContainer);

    return GestureDetector(
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: enabled
          ? () {
              if (widget.enableSound) {
                // ignore: discarded_futures
                NeoButtonSound.play();
              }
              widget.onPressed!.call();
            }
          : null,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        tween: Tween<double>(
          begin: 0,
          end: _pressed && enabled ? 1 : 0,
        ),
        builder: (context, t, child) {
          final d = widget.offset * t;
          return Transform.translate(
            offset: Offset(d, d),
            child: child,
          );
        },
        child: Container(
          margin: EdgeInsets.only(right: widget.offset, bottom: widget.offset),
          padding: widget.padding,
          constraints: widget.expand
              ? const BoxConstraints(minWidth: double.infinity)
              : null,
          decoration: BoxDecoration(
            color: enabled ? fill : fill.withValues(alpha: 0.5),
            border: Border.all(
              color: AppColors.stroke,
              width: widget.borderWidth,
            ),
            boxShadow: [
              if (enabled && !_pressed)
                BoxShadow(
                  color: AppColors.shadow,
                  offset: Offset(widget.offset, widget.offset),
                  blurRadius: 0,
                ),
            ],
          ),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 10),
              if (widget.leading != null) ...[
                widget.leading!,
                const SizedBox(width: 10),
              ] else if (widget.icon != null) ...[
                Icon(widget.icon, color: fg, size: 24),
                const SizedBox(width: 10),
              ],
              Text(
                _upper,
                textAlign: TextAlign.center,
                style: _baseStyle.copyWith(
                  fontSize: widget.fontSize,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
