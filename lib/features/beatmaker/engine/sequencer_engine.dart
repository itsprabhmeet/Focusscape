import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/pattern.dart';
import 'beat_clock.dart';
import 'sample_player_pool.dart';

/// Core step sequencer engine.
/// Advances through pattern steps using BeatClock timing
/// and triggers samples via the SamplePlayerPool.
class SequencerEngine {
  Pattern pattern;
  final SamplePlayerPool pool;

  int currentStep = 0;
  bool isPlaying = false;
  Timer? _scheduler;

  /// Called on each step advance so the UI can update the playhead.
  ValueChanged<int>? onStepChanged;

  SequencerEngine(this.pattern, this.pool);

  void start() {
    if (isPlaying) return;
    isPlaying = true;
    currentStep = 0;
    final clock = BeatClock(bpm: pattern.bpm.toDouble(), swing: pattern.swing);
    _tick(clock);
  }

  void stop() {
    isPlaying = false;
    _scheduler?.cancel();
    currentStep = 0;
    onStepChanged?.call(-1);
  }

  void updateBpm(int bpm) {
    pattern.bpm = bpm;
    // If playing, the new BPM takes effect on the next tick
  }

  void updateSwing(double swing) {
    pattern.swing = swing;
  }

  void _tick(BeatClock clock) {
    if (!isPlaying) return;

    _playStep(currentStep);
    onStepChanged?.call(currentStep);

    // Recreate clock each tick to pick up live BPM/swing changes
    final liveClock = BeatClock(bpm: pattern.bpm.toDouble(), swing: pattern.swing);

    _scheduler = Timer(liveClock.stepDelay(currentStep), () {
      currentStep = (currentStep + 1) % pattern.stepCount;
      _tick(liveClock);
    });
  }

  void _playStep(int step) {
    // Determine if any track has solo enabled
    final hasSolo = pattern.tracks.any((t) => t.solo);

    for (final track in pattern.tracks) {
      // Skip muted tracks; if solo mode is on, skip non-solo tracks
      if (track.muted) continue;
      if (hasSolo && !track.solo) continue;

      final s = track.steps[step];
      if (s.active) {
        pool.trigger(
          track.id,
          volume: track.volume * s.velocity,
        );
      }
    }
  }

  void dispose() {
    stop();
    pool.dispose();
  }
}
