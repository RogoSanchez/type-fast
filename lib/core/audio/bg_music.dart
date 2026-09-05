import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class BgMusic {
  static AudioPlayer _player = AudioPlayer();
  static bool _ready = false;
  static bool _unsupported = false;
  static bool _playing = false;
  static bool _enabled = true;
  static Future<void>? _initFuture;

  static bool get isPlaying => _playing;
  static bool get isReady => _ready;
  static bool get isEnabled => _enabled;

  static void setEnabled(bool enabled) {
    _enabled = enabled;
    if (!_enabled) {
      pause();
    } else if (_ready && !_playing) {
      resume();
    }
  }

  static Future<void> init() async {
    if (_ready || _unsupported) return;
    if (_initFuture != null) {
      try {
        await _initFuture;
      } catch (_) {}
      return;
    }
    _initFuture = _doInit();
    try {
      await _initFuture;
    } finally {
      _initFuture = null;
    }
  }

  static Future<void> _doInit() async {
    try {
      try {
        _enabled = Hive.box('userPrefs').get('soundEnabled', defaultValue: true) as bool;
      } catch (_) {}
      _player.audioCache = AudioCache(prefix: 'assets/');
      await _player.setAudioContext(AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
        respectSilence: false,
      ).build());
      await _player.setPlayerMode(PlayerMode.mediaPlayer);
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.40);
      await _player.setSource(AssetSource('sounds/bg_sound.ogg'));
      _ready = true;
      if (kDebugMode) debugPrint('[BgMusic] preload ready');
    } catch (e, s) {
      if (kDebugMode) debugPrint('[BgMusic] init failed: $e\n$s');
      _unsupported = true;
    }
  }

  static Future<void> play() async {
    if (_unsupported || !_enabled) return;
    if (!_ready) {
      await init();
      if (!_ready) return;
    }
    if (_playing) return;
    try {
      await _player.resume();
      _playing = true;
      if (kDebugMode) debugPrint('[BgMusic] play loop');
    } catch (e, s) {
      if (kDebugMode) debugPrint('[BgMusic] play failed: $e\n$s');
      try {
        await _player.play(
          AssetSource('sounds/bg_sound.ogg'),
          volume: 0.35,
          mode: PlayerMode.mediaPlayer,
        );
        await _player.setReleaseMode(ReleaseMode.loop);
        _playing = true;
      } catch (_) {
        _unsupported = true;
      }
    }
  }

  static Future<void> pause() async {
    if (!_playing) return;
    try {
      await _player.pause();
      _playing = false;
    } catch (_) {}
  }

  static Future<void> resume() async {
    if (_unsupported || _playing || !_enabled) return;
    try {
      await _player.resume();
      _playing = true;
    } catch (_) {}
  }

  static Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    _playing = false;
  }

  static Future<void> setVolume(double v) async {
    try {
      await _player.setVolume(v.clamp(0.0, 1.0));
    } catch (_) {}
  }

  static Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (_) {}
    _player = AudioPlayer();
    _ready = false;
    _playing = false;
  }
}
