import 'track.dart';

/// Represents a full beat pattern with multiple tracks.
class Pattern {
  final String id;
  String name;
  int bpm;
  double swing; // 0.0–0.5
  List<Track> tracks;

  Pattern({
    required this.id,
    this.name = 'New Beat',
    this.bpm = 85,
    this.swing = 0.1,
    List<Track>? tracks,
  }) : tracks = tracks ?? Track.defaultTracks();

  int get stepCount => tracks.isNotEmpty ? tracks.first.steps.length : 16;

  /// Serialize for database storage.
  Map<String, dynamic> toMap() => {
        'name': name,
        'bpm': bpm,
        'swing': swing,
        'tracks': tracks.map((t) => t.toMap()).toList(),
      };
}
