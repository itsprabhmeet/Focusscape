import 'database_helper.dart';

/// Data access object for beat maker patterns.
class BeatPatternDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Save a full pattern with tracks and steps.
  Future<int> savePattern({
    required String name,
    required int bpm,
    required double swing,
    required List<Map<String, dynamic>> tracks,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    return db.transaction((txn) async {
      final patternId = await txn.insert('beat_patterns', {
        'name': name,
        'bpm': bpm,
        'swing': swing,
        'created_at': DateTime.now().toIso8601String(),
      });

      for (final track in tracks) {
        final trackRowId = await txn.insert('beat_pattern_tracks', {
          'pattern_id': patternId,
          'track_id': track['track_id'],
          'volume': track['volume'],
          'muted': (track['muted'] as bool) ? 1 : 0,
          'solo': (track['solo'] as bool) ? 1 : 0,
        });

        final steps = track['steps'] as List<Map<String, dynamic>>;
        for (int i = 0; i < steps.length; i++) {
          await txn.insert('beat_pattern_steps', {
            'track_row_id': trackRowId,
            'step_index': i,
            'active': steps[i]['active'] ? 1 : 0,
            'velocity': steps[i]['velocity'],
          });
        }
      }

      return patternId;
    });
  }

  /// Get all patterns (summary only — no tracks/steps).
  Future<List<Map<String, dynamic>>> getAllPatterns() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    return db.query(
      'beat_patterns',
      orderBy: 'created_at DESC',
    );
  }

  /// Load a full pattern with all tracks and steps.
  Future<Map<String, dynamic>?> loadPattern(int patternId) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final patterns = await db.query(
      'beat_patterns',
      where: 'id = ?',
      whereArgs: [patternId],
    );

    if (patterns.isEmpty) return null;

    final pattern = Map<String, dynamic>.from(patterns.first);

    final trackRows = await db.query(
      'beat_pattern_tracks',
      where: 'pattern_id = ?',
      whereArgs: [patternId],
      orderBy: 'id ASC',
    );

    final tracksWithSteps = <Map<String, dynamic>>[];
    for (final trackRow in trackRows) {
      final track = Map<String, dynamic>.from(trackRow);
      final steps = await db.query(
        'beat_pattern_steps',
        where: 'track_row_id = ?',
        whereArgs: [trackRow['id']],
        orderBy: 'step_index ASC',
      );
      track['steps'] = steps;
      tracksWithSteps.add(track);
    }

    pattern['tracks'] = tracksWithSteps;
    return pattern;
  }

  /// Update an existing pattern.
  Future<void> updatePattern({
    required int patternId,
    required String name,
    required int bpm,
    required double swing,
    required List<Map<String, dynamic>> tracks,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return;

    await db.transaction((txn) async {
      await txn.update(
        'beat_patterns',
        {'name': name, 'bpm': bpm, 'swing': swing},
        where: 'id = ?',
        whereArgs: [patternId],
      );

      final existingTracks = await txn.query(
        'beat_pattern_tracks',
        columns: ['id'],
        where: 'pattern_id = ?',
        whereArgs: [patternId],
      );
      for (final t in existingTracks) {
        await txn.delete(
          'beat_pattern_steps',
          where: 'track_row_id = ?',
          whereArgs: [t['id']],
        );
      }
      await txn.delete(
        'beat_pattern_tracks',
        where: 'pattern_id = ?',
        whereArgs: [patternId],
      );

      for (final track in tracks) {
        final trackRowId = await txn.insert('beat_pattern_tracks', {
          'pattern_id': patternId,
          'track_id': track['track_id'],
          'volume': track['volume'],
          'muted': (track['muted'] as bool) ? 1 : 0,
          'solo': (track['solo'] as bool) ? 1 : 0,
        });

        final steps = track['steps'] as List<Map<String, dynamic>>;
        for (int i = 0; i < steps.length; i++) {
          await txn.insert('beat_pattern_steps', {
            'track_row_id': trackRowId,
            'step_index': i,
            'active': steps[i]['active'] ? 1 : 0,
            'velocity': steps[i]['velocity'],
          });
        }
      }
    });
  }

  /// Delete a pattern.
  Future<int> deletePattern(int patternId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    final trackRows = await db.query(
      'beat_pattern_tracks',
      columns: ['id'],
      where: 'pattern_id = ?',
      whereArgs: [patternId],
    );
    for (final t in trackRows) {
      await db.delete(
        'beat_pattern_steps',
        where: 'track_row_id = ?',
        whereArgs: [t['id']],
      );
    }
    await db.delete(
      'beat_pattern_tracks',
      where: 'pattern_id = ?',
      whereArgs: [patternId],
    );
    return db.delete(
      'beat_patterns',
      where: 'id = ?',
      whereArgs: [patternId],
    );
  }
}
