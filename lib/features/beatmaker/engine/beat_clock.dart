/// Sample-accurate timing for the step sequencer.
/// Calculates step delays with optional swing for groove.
class BeatClock {
  final double bpm;
  final double swing; // 0.0 to 0.5
  static const stepsPerBeat = 4; // 16th notes

  BeatClock({required this.bpm, this.swing = 0.0});

  /// Base duration of one step in microseconds.
  Duration get stepDuration =>
      Duration(microseconds: (60000000 / bpm / stepsPerBeat).round());

  /// Returns the actual delay for a given step, applying swing offset
  /// to off-beat (odd-numbered) steps.
  Duration stepDelay(int stepIndex) {
    final base = stepDuration;
    final isOffBeat = stepIndex.isOdd;
    if (!isOffBeat || swing <= 0) return base;

    final swingOffset = Duration(
      microseconds: (base.inMicroseconds * swing).round(),
    );
    return base + swingOffset;
  }
}
