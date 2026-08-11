import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Pool of pre-loaded AudioPlayer instances per sample.
/// Uses round-robin to avoid allocating new players on every trigger.
class SamplePlayerPool {
  final Map<String, List<AudioPlayer>> _pool = {};
  static const poolSizePerSample = 4;
  bool _initialized = false;

  /// Pre-load all samples into the pool.
  Future<void> preload(Map<String, String> samplePaths) async {
    if (_initialized) return;

    for (final entry in samplePaths.entries) {
      final players = <AudioPlayer>[];
      for (int i = 0; i < poolSizePerSample; i++) {
        try {
          final p = AudioPlayer();
          await p.setUrl(entry.value);
          players.add(p);
        } catch (e) {
          debugPrint('Failed to preload ${entry.key}: $e');
        }
      }
      _pool[entry.key] = players;
    }
    _initialized = true;
  }

  /// Trigger a sample with the given volume.
  /// Uses round-robin to find an idle player.
  void trigger(String sampleId, {double volume = 1.0}) {
    final players = _pool[sampleId];
    if (players == null || players.isEmpty) return;

    // Find an idle player, or reuse the first one
    AudioPlayer? player;
    for (final p in players) {
      if (!p.playing) {
        player = p;
        break;
      }
    }
    player ??= players.first;

    player.seek(Duration.zero);
    player.setVolume(volume.clamp(0.0, 1.0));
    player.play();
  }

  /// Dispose all players.
  Future<void> dispose() async {
    for (final players in _pool.values) {
      for (final p in players) {
        await p.dispose();
      }
    }
    _pool.clear();
    _initialized = false;
  }
}
