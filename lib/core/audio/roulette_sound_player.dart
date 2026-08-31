import 'package:flame_audio/flame_audio.dart';

/// Reproduce, una única vez por giro, el sonido de la ruleta de Basta
/// (`assets/sounds/ruleta.wav`, ~2s) al arrancar la animación.
///
/// Un solo [AudioPlayer]: no hace falta solapar reproducciones (a diferencia
/// del tick por letra que reemplaza), solo asegurar que un giro nuevo corta
/// el anterior antes de arrancar el suyo.
///
/// Todo va en un `try/catch`: si la plataforma no tiene implementado el
/// plugin de audio (p. ej. en `flutter test`, o un target sin el canal
/// nativo), se traga el error y la ruleta sigue girando en silencio en vez de
/// romper la animación.
class RouletteSoundPlayer {
  final AudioPlayer _player = AudioPlayer();
  bool _unsupported = false;

  /// Corta cualquier reproducción en curso y arranca el sonido desde cero.
  Future<void> play() async {
    if (_unsupported) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/ruleta.wav'));
    } catch (_) {
      _unsupported = true;
    }
  }

  /// Corta el sonido si estuviera sonando (p. ej. si la animación se
  /// interrumpe antes de que el audio termine sus ~2s).
  Future<void> stop() async {
    if (_unsupported) return;
    try {
      await _player.stop();
    } catch (_) {
      // Sin soporte de audio, o ya estaba detenido: ignorar.
    }
  }

  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (_) {
      // Sin soporte de audio: ignorar.
    }
  }
}
