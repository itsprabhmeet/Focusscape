import 'package:flutter/material.dart';
import '../models/pattern.dart';
import '../models/track.dart';
import '../engine/sequencer_engine.dart';
import '../engine/sample_player_pool.dart';
import '../../../shared/utils/audio_generator.dart';
import '../../../data/beat_pattern_dao.dart';

class SequencerProvider extends ChangeNotifier {
  late Pattern _pattern;
  late SamplePlayerPool _pool;
  late SequencerEngine _engine;
  bool _initialized = false;
  bool _isLoading = true;
  int _currentStep = -1;
  final BeatPatternDao _patternDao = BeatPatternDao();

  // Saved patterns cache
  List<Map<String, dynamic>> _savedPatterns = [];

  SequencerProvider() {
    _pattern = Pattern(id: 'default');
    _pool = SamplePlayerPool();
    _engine = SequencerEngine(_pattern, _pool);
    _engine.onStepChanged = (step) {
      _currentStep = step;
      notifyListeners();
    };
    _init();
  }

  Pattern get pattern => _pattern;
  bool get isPlaying => _engine.isPlaying;
  bool get isLoading => _isLoading;
  int get currentStep => _currentStep;
  int get bpm => _pattern.bpm;
  double get swing => _pattern.swing;
  List<Map<String, dynamic>> get savedPatterns => _savedPatterns;

  Future<void> _init() async {
    final uris = await AudioGenerator.ensureGenerated();

    // Build sample URIs map
    final sampleUris = <String, String>{};
    for (final track in _pattern.tracks) {
      final uri = uris[track.id];
      if (uri != null) {
        sampleUris[track.id] = uri;
      }
    }

    await _pool.preload(sampleUris);
    await _refreshPatterns();
    _initialized = true;
    _isLoading = false;
    notifyListeners();
  }

  void toggleStep(int trackIndex, int stepIndex) {
    final track = _pattern.tracks[trackIndex];
    track.steps[stepIndex].active = !track.steps[stepIndex].active;
    notifyListeners();
  }

  void togglePlay() {
    if (!_initialized) return;
    if (_engine.isPlaying) {
      _engine.stop();
    } else {
      _engine.start();
    }
    notifyListeners();
  }

  void stop() {
    _engine.stop();
    _currentStep = -1;
    notifyListeners();
  }

  void setBpm(int bpm) {
    _pattern.bpm = bpm.clamp(60, 180);
    _engine.updateBpm(_pattern.bpm);
    notifyListeners();
  }

  void setSwing(double swing) {
    _pattern.swing = swing.clamp(0.0, 0.5);
    _engine.updateSwing(_pattern.swing);
    notifyListeners();
  }

  void toggleMute(int trackIndex) {
    _pattern.tracks[trackIndex].muted = !_pattern.tracks[trackIndex].muted;
    notifyListeners();
  }

  void toggleSolo(int trackIndex) {
    _pattern.tracks[trackIndex].solo = !_pattern.tracks[trackIndex].solo;
    notifyListeners();
  }

  void setTrackVolume(int trackIndex, double volume) {
    _pattern.tracks[trackIndex].volume = volume;
    notifyListeners();
  }

  void clearPattern() {
    for (final track in _pattern.tracks) {
      for (final step in track.steps) {
        step.active = false;
      }
    }
    notifyListeners();
  }

  // ── Pattern persistence ──────────────────────────────────────────

  /// Save the current pattern to the database with a given name.
  Future<int> saveCurrentPattern(String name) async {
    final map = _pattern.toMap();
    final id = await _patternDao.savePattern(
      name: name,
      bpm: map['bpm'] as int,
      swing: map['swing'] as double,
      tracks: (map['tracks'] as List).cast<Map<String, dynamic>>(),
    );
    await _refreshPatterns();
    notifyListeners();
    return id;
  }

  /// Load a saved pattern from the database and apply it.
  Future<void> loadSavedPattern(int patternId) async {
    final data = await _patternDao.loadPattern(patternId);
    if (data == null) return;

    // Stop playback before loading
    if (_engine.isPlaying) {
      _engine.stop();
    }

    _pattern.name = data['name'] as String;
    _pattern.bpm = data['bpm'] as int;
    _pattern.swing = (data['swing'] as num).toDouble();
    _engine.updateBpm(_pattern.bpm);
    _engine.updateSwing(_pattern.swing);

    // Apply track/step data
    final trackRows = data['tracks'] as List<Map<String, dynamic>>;
    for (final trackRow in trackRows) {
      final trackId = trackRow['track_id'] as String;
      final matchingTrack = _pattern.tracks.cast<Track?>().firstWhere(
            (t) => t?.id == trackId,
            orElse: () => null,
          );
      if (matchingTrack != null) {
        final stepRows =
            (trackRow['steps'] as List).cast<Map<String, dynamic>>();
        matchingTrack.applyFromMap(trackRow, stepRows);
      }
    }

    _currentStep = -1;
    notifyListeners();
  }

  /// Delete a saved pattern.
  Future<void> deleteSavedPattern(int patternId) async {
    await _patternDao.deletePattern(patternId);
    await _refreshPatterns();
    notifyListeners();
  }

  Future<void> _refreshPatterns() async {
    _savedPatterns = await _patternDao.getAllPatterns();
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }
}
