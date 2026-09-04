import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class NeoButtonSound {
  static AudioPool? _pool;
  static Future<AudioPool>? _initFuture;
  static bool _unsupported = false;
  static bool _enabled = true;

  static void setEnabled(bool enabled) => _enabled = enabled;
  static bool get isEnabled => _enabled;

  static Future<void> init() async {
    try {
      _enabled = Hive.box('userPrefs').get('soundEnabled', defaultValue: true) as bool;
    } catch (_) {}
    if (_pool != null || _unsupported) return;
    if (_initFuture != null) {
      try {
        await _initFuture;
      } catch (e) {
        if (kDebugMode) debugPrint('[NeoButtonSound] init await error: $e');
      }
      return;
    }
    _initFuture = AudioPool.create(
      source: AssetSource('sounds/neo_button_click.wav'),
      audioCache: AudioCache(prefix: 'assets/'),
      maxPlayers: 8,
      minPlayers: 4,
      playerMode: PlayerMode.mediaPlayer,
      audioContext: AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
        respectSilence: false,
      ).build(),
    );
    try {
      _pool = await _initFuture;
      if (kDebugMode) debugPrint('[NeoButtonSound] pool ready mediaPlayer 8/4');
    } catch (e, s) {
      if (kDebugMode) debugPrint('[NeoButtonSound] pool create failed: $e\n$s');
      _unsupported = true;
    } finally {
      _initFuture = null;
    }
  }

  static Future<void> play() async {
    if (!_enabled) return;
    if (_unsupported) {
      await _fallbackPlay();
      return;
    }
    try {
      final pool = _pool ?? await _ensurePool();
      if (pool == null) {
        await _fallbackPlay();
        return;
      }
      await pool.start(volume: 0.20);
    } catch (e, s) {
      if (kDebugMode) debugPrint('[NeoButtonSound] play pool failed: $e\n$s -> fallback');
      await _fallbackPlay();
    }
  }

  static Future<void> _fallbackPlay() async {
    if (!_enabled) return;
    try {
      final p = AudioPlayer();
      p.audioCache = AudioCache(prefix: 'assets/');
      await p.setAudioContext(AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
        respectSilence: false,
      ).build());
      await p.play(AssetSource('sounds/neo_button_click.wav'), volume: 1.0);
      unawaited(p.onPlayerComplete.first.then((_) => p.dispose()).catchError((_) {
        try { p.dispose(); } catch (_) {}
      }));
      Future.delayed(const Duration(seconds: 2), () {
        try { p.dispose(); } catch (_) {}
      });
    } catch (e, s) {
      if (kDebugMode) debugPrint('[NeoButtonSound] fallback failed: $e\n$s');
    }
  }

  static Future<AudioPool?> _ensurePool() async {
    if (_pool != null) return _pool;
    if (_initFuture != null) {
      try {
        return await _initFuture;
      } catch (_) {
        return null;
      }
    }
    await init();
    return _pool;
  }

  static Future<void> dispose() async {
    try {
      await _pool?.dispose();
    } catch (_) {}
    _pool = null;
  }
}
