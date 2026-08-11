enum TimerPhase { work, shortBreak, longBreak, idle }

class TimerState {
  final TimerPhase phase;
  final Duration remaining;
  final Duration total;
  final int sessionsCompleted;
  final bool isRunning;

  const TimerState({
    this.phase = TimerPhase.idle,
    this.remaining = const Duration(minutes: 25),
    this.total = const Duration(minutes: 25),
    this.sessionsCompleted = 0,
    this.isRunning = false,
  });

  double get progress {
    if (total.inSeconds == 0) return 0;
    return 1.0 - (remaining.inSeconds / total.inSeconds);
  }

  String get timeString {
    final mins = remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String get phaseLabel {
    switch (phase) {
      case TimerPhase.work:
        return 'Focus Time';
      case TimerPhase.shortBreak:
        return 'Short Break';
      case TimerPhase.longBreak:
        return 'Long Break';
      case TimerPhase.idle:
        return 'Ready to Focus';
    }
  }

  TimerState copyWith({
    TimerPhase? phase,
    Duration? remaining,
    Duration? total,
    int? sessionsCompleted,
    bool? isRunning,
  }) {
    return TimerState(
      phase: phase ?? this.phase,
      remaining: remaining ?? this.remaining,
      total: total ?? this.total,
      sessionsCompleted: sessionsCompleted ?? this.sessionsCompleted,
      isRunning: isRunning ?? this.isRunning,
    );
  }

  // Durations
  static const Duration workDuration = Duration(minutes: 25);
  static const Duration shortBreakDuration = Duration(minutes: 5);
  static const Duration longBreakDuration = Duration(minutes: 15);
  static const int sessionsBeforeLongBreak = 4;

  /// Serialize state for logging a completed session to the database.
  Map<String, dynamic> toSessionMap() => {
        'phase': phase.name,
        'duration_seconds': total.inSeconds,
        'sessions_completed': sessionsCompleted,
      };
}
