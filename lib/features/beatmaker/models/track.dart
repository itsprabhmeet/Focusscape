import 'package:flutter/material.dart';
import 'step.dart';

/// Represents one instrument row in the step sequencer.
class Track {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  double volume;
  bool muted;
  bool solo;
  List<BeatStep> steps;

  Track({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.volume = 0.8,
    this.muted = false,
    this.solo = false,
    int stepCount = 16,
  }) : steps = List.generate(stepCount, (_) => BeatStep());

  /// Serialize for database storage.
  Map<String, dynamic> toMap() => {
        'track_id': id,
        'volume': volume,
        'muted': muted,
        'solo': solo,
        'steps': steps.map((s) => s.toJson()).toList(),
      };

  /// Restore mutable state from a database row.
  void applyFromMap(Map<String, dynamic> map, List<Map<String, dynamic>> stepRows) {
    volume = (map['volume'] as num?)?.toDouble() ?? 0.8;
    muted = (map['muted'] as int?) == 1;
    solo = (map['solo'] as int?) == 1;
    for (int i = 0; i < stepRows.length && i < steps.length; i++) {
      steps[i].active = (stepRows[i]['active'] as int?) == 1;
      steps[i].velocity = (stepRows[i]['velocity'] as num?)?.toDouble() ?? 1.0;
    }
  }

  static List<Track> defaultTracks() {
    return [
      Track(
        id: 'kick',
        name: 'Kick',
        icon: Icons.circle,
        color: const Color(0xFFFF6B6B),
      ),
      Track(
        id: 'snare',
        name: 'Snare',
        icon: Icons.circle_outlined,
        color: const Color(0xFFFFE66D),
      ),
      Track(
        id: 'hihat',
        name: 'Hi-Hat',
        icon: Icons.change_history,
        color: const Color(0xFF4ECDC4),
      ),
      Track(
        id: 'clap',
        name: 'Clap',
        icon: Icons.pan_tool_outlined,
        color: const Color(0xFFFF9FF3),
      ),
      Track(
        id: 'tom',
        name: 'Tom',
        icon: Icons.lens_outlined,
        color: const Color(0xFFA29BFE),
      ),
      Track(
        id: 'rim',
        name: 'Rim',
        icon: Icons.radio_button_unchecked,
        color: const Color(0xFF6C5CE7),
      ),
      Track(
        id: 'perc',
        name: 'Perc',
        icon: Icons.hexagon_outlined,
        color: const Color(0xFF00B894),
      ),
      Track(
        id: 'shaker',
        name: 'Shaker',
        icon: Icons.grain,
        color: const Color(0xFFFD79A8),
      ),
    ];
  }
}
