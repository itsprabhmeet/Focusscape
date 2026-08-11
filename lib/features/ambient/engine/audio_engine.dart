import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/sound_layer.dart';
import '../../../shared/utils/audio_generator.dart';

/// Multi-track ambient audio engine.
/// Manages seamless looping of up to 8 simultaneous sound layers.
class AudioEngine {
  final Map<String, AudioPlayer> _players = {};
  double masterVolume = 0.8;
  bool _initialized = false;

  /// Initialize the engine — preload all players.
  Future<void> init(List<SoundLayer> layers) async {
    if (_initialized) return;

    final uris = await AudioGenerator.ensureGenerated();

    for (final layer in layers) {
      final player = AudioPlayer();
      try {
        final uri = uris[layer.id];
        if (uri != null) {
          await player.setUrl(uri);
          await player.setLoopMode(LoopMode.one);
          await player.setVolume(0);
          _players[layer.id] = player;
        }
      } catch (e) {
        debugPrint('Failed to load audio for ${layer.id}: $e');
      }
    }

    _initialized = true;
  }

  /// Toggle a sound layer on or off.
  Future<void> toggleLayer(SoundLayer layer) async {
    final player = _players[layer.id];
    if (player == null) return;

    if (layer.isActive) {
      // Fade in
      await player.setVolume(layer.volume * masterVolume);
      await player.play();
    } else {
      // Fade out then pause
      await _fadeOut(player, duration: const Duration(milliseconds: 200));
      await player.pause();
      await player.seek(Duration.zero);
    }
  }

  /// Update volume for a specific layer.
  void setLayerVolume(String layerId, double volume) {
    final player = _players[layerId];
    if (player != null && player.playing) {
      player.setVolume(volume * masterVolume);
    }
  }

  Future<void> _fadeOut(AudioPlayer player,
      {Duration duration = const Duration(milliseconds: 500)}) async {
    final startVol = player.volume;
    const steps = 20;
    final stepDuration = duration ~/ steps;

    for (int i = steps; i >= 0; i--) {
      if (!player.playing) return;
      await player.setVolume(startVol * (i / steps));
      await Future.delayed(stepDuration);
    }
  }

  /// Dispose all players.
  Future<void> dispose() async {
    for (final player in _players.values) {
      await player.dispose();
    }
    _players.clear();
    _initialized = false;
  }
}
