import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Singleton helper that manages the FocusScape SQLite database.
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const String _dbName = 'focusscape.db';
  static const int _dbVersion = 1;

  /// Returns the open database, creating it on first access.
  /// Returns null when running on Flutter Web where native sqflite is unavailable.
  Future<Database?> get database async {
    if (kIsWeb) return null;
    _database ??= await _initDatabase();
    return _database;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ── Focus Sessions ──────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE focus_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phase TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        sessions_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // ── Ambient Presets ─────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE ambient_presets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ambient_preset_layers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        preset_id INTEGER NOT NULL,
        sound_id TEXT NOT NULL,
        volume REAL NOT NULL DEFAULT 0.5,
        is_active INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (preset_id) REFERENCES ambient_presets (id)
          ON DELETE CASCADE
      )
    ''');

    // ── Beat Patterns ───────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE beat_patterns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        bpm INTEGER NOT NULL DEFAULT 85,
        swing REAL NOT NULL DEFAULT 0.1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE beat_pattern_tracks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pattern_id INTEGER NOT NULL,
        track_id TEXT NOT NULL,
        volume REAL NOT NULL DEFAULT 0.8,
        muted INTEGER NOT NULL DEFAULT 0,
        solo INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (pattern_id) REFERENCES beat_patterns (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE beat_pattern_steps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        track_row_id INTEGER NOT NULL,
        step_index INTEGER NOT NULL,
        active INTEGER NOT NULL DEFAULT 0,
        velocity REAL NOT NULL DEFAULT 1.0,
        FOREIGN KEY (track_row_id) REFERENCES beat_pattern_tracks (id)
          ON DELETE CASCADE
      )
    ''');
  }

  /// Close the database (useful for testing or cleanup).
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
