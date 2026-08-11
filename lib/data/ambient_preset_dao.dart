import 'database_helper.dart';

/// Data access object for ambient soundscape presets.
class AmbientPresetDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Save a new preset with its layer settings.
  Future<int> savePreset({
    required String name,
    required List<Map<String, dynamic>> layers,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    return db.transaction((txn) async {
      final presetId = await txn.insert('ambient_presets', {
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
      });

      for (final layer in layers) {
        await txn.insert('ambient_preset_layers', {
          'preset_id': presetId,
          'sound_id': layer['sound_id'],
          'volume': layer['volume'],
          'is_active': (layer['is_active'] as bool) ? 1 : 0,
        });
      }

      return presetId;
    });
  }

  /// Get all presets (without layer details).
  Future<List<Map<String, dynamic>>> getAllPresets() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    return db.query(
      'ambient_presets',
      orderBy: 'created_at DESC',
    );
  }

  /// Load a single preset with all its layers.
  Future<Map<String, dynamic>?> loadPreset(int presetId) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final presets = await db.query(
      'ambient_presets',
      where: 'id = ?',
      whereArgs: [presetId],
    );

    if (presets.isEmpty) return null;

    final preset = Map<String, dynamic>.from(presets.first);
    final layers = await db.query(
      'ambient_preset_layers',
      where: 'preset_id = ?',
      whereArgs: [presetId],
    );

    preset['layers'] = layers;
    return preset;
  }

  /// Update a preset's name and layers.
  Future<void> updatePreset({
    required int presetId,
    required String name,
    required List<Map<String, dynamic>> layers,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return;

    await db.transaction((txn) async {
      await txn.update(
        'ambient_presets',
        {'name': name},
        where: 'id = ?',
        whereArgs: [presetId],
      );

      await txn.delete(
        'ambient_preset_layers',
        where: 'preset_id = ?',
        whereArgs: [presetId],
      );

      for (final layer in layers) {
        await txn.insert('ambient_preset_layers', {
          'preset_id': presetId,
          'sound_id': layer['sound_id'],
          'volume': layer['volume'],
          'is_active': (layer['is_active'] as bool) ? 1 : 0,
        });
      }
    });
  }

  /// Delete a preset and its layers.
  Future<int> deletePreset(int presetId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    await db.delete(
      'ambient_preset_layers',
      where: 'preset_id = ?',
      whereArgs: [presetId],
    );
    return db.delete(
      'ambient_presets',
      where: 'id = ?',
      whereArgs: [presetId],
    );
  }
}
