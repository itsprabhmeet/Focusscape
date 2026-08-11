/// Represents a single cell in the step sequencer grid.
class BeatStep {
  bool active;
  double velocity; // 0.0–1.0, for humanized dynamics

  BeatStep({this.active = false, this.velocity = 1.0});

  Map<String, dynamic> toJson() => {'active': active, 'velocity': velocity};
}
