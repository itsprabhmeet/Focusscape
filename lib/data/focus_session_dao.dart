import 'database_helper.dart';

/// Data access object for pomodoro focus session history.
class FocusSessionDao {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Log a completed session (work, shortBreak, or longBreak).
  Future<int> insertSession({
    required String phase,
    required int durationSeconds,
    required int sessionsCompleted,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return db.insert('focus_sessions', {
      'phase': phase,
      'duration_seconds': durationSeconds,
      'completed_at': DateTime.now().toIso8601String(),
      'sessions_completed': sessionsCompleted,
    });
  }

  /// Get all sessions, newest first.
  Future<List<Map<String, dynamic>>> getAllSessions() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    return db.query(
      'focus_sessions',
      orderBy: 'completed_at DESC',
    );
  }

  /// Get sessions completed on a specific date.
  Future<List<Map<String, dynamic>>> getSessionsByDate(DateTime date) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final dateStr = date.toIso8601String().substring(0, 10); // YYYY-MM-DD
    return db.query(
      'focus_sessions',
      where: "completed_at LIKE ?",
      whereArgs: ['$dateStr%'],
      orderBy: 'completed_at DESC',
    );
  }

  /// Total focus minutes (work phases only).
  Future<int> getTotalFocusMinutes() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      "SELECT COALESCE(SUM(duration_seconds), 0) as total "
      "FROM focus_sessions WHERE phase = 'work'",
    );
    final totalSeconds = result.first['total'] as int? ?? 0;
    return totalSeconds ~/ 60;
  }

  /// Total number of completed work sessions.
  Future<int> getTotalWorkSessions() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as count FROM focus_sessions WHERE phase = 'work'",
    );
    return result.first['count'] as int? ?? 0;
  }

  /// Calculate the current consecutive-day streak.
  Future<int> getStreakDays() async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final result = await db.rawQuery(
      "SELECT DISTINCT DATE(completed_at) as day "
      "FROM focus_sessions WHERE phase = 'work' "
      "ORDER BY day DESC",
    );

    if (result.isEmpty) return 0;

    int streak = 0;
    DateTime expected = DateTime.now();

    for (final row in result) {
      final dayStr = row['day'] as String;
      final day = DateTime.parse(dayStr);

      // Compare date only (ignore time)
      final expectedDate = DateTime(expected.year, expected.month, expected.day);
      final actualDate = DateTime(day.year, day.month, day.day);

      if (actualDate == expectedDate) {
        streak++;
        expected = expected.subtract(const Duration(days: 1));
      } else if (streak == 0 &&
          actualDate ==
              expectedDate.subtract(const Duration(days: 1))) {
        // Allow starting from yesterday if no session today yet
        streak = 1;
        expected = actualDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }
}
