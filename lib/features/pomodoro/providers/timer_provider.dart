import 'dart:async';
import 'package:flutter/material.dart';
import '../models/timer_state.dart';
import '../../../data/focus_session_dao.dart';

class TimerProvider extends ChangeNotifier {
  TimerState _state = const TimerState();
  Timer? _timer;
  final FocusSessionDao _sessionDao = FocusSessionDao();

  // Cached stats
  int _totalFocusMinutes = 0;
  int _totalWorkSessions = 0;
  int _streakDays = 0;

  TimerProvider() {
    _loadStats();
  }

  TimerState get state => _state;
  int get totalFocusMinutes => _totalFocusMinutes;
  int get totalWorkSessions => _totalWorkSessions;
  int get streakDays => _streakDays;

  /// Called from the UI when the ambient engine reference is needed for fade.
  /// For simplicity, ambient fade is handled externally via a callback.
  VoidCallback? onWorkStart;
  VoidCallback? onBreakStart;

  Future<void> _loadStats() async {
    _totalFocusMinutes = await _sessionDao.getTotalFocusMinutes();
    _totalWorkSessions = await _sessionDao.getTotalWorkSessions();
    _streakDays = await _sessionDao.getStreakDays();
    notifyListeners();
  }

  void start() {
    if (_state.isRunning) return;

    if (_state.phase == TimerPhase.idle) {
      _state = _state.copyWith(
        phase: TimerPhase.work,
        remaining: TimerState.workDuration,
        total: TimerState.workDuration,
        isRunning: true,
      );
      onWorkStart?.call();
    } else {
      _state = _state.copyWith(isRunning: true);
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _state = _state.copyWith(isRunning: false);
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    _state = const TimerState();
    notifyListeners();
  }

  void skip() {
    _timer?.cancel();
    _transitionToNext();
  }

  void _tick() {
    if (_state.remaining.inSeconds <= 0) {
      _timer?.cancel();
      _transitionToNext();
      return;
    }

    _state = _state.copyWith(
      remaining: _state.remaining - const Duration(seconds: 1),
    );
    notifyListeners();
  }

  void _transitionToNext() {
    // Log the completed phase to the database
    _logCompletedPhase();

    switch (_state.phase) {
      case TimerPhase.work:
        final completed = _state.sessionsCompleted + 1;
        final isLongBreak = completed % TimerState.sessionsBeforeLongBreak == 0;

        if (isLongBreak) {
          _state = _state.copyWith(
            phase: TimerPhase.longBreak,
            remaining: TimerState.longBreakDuration,
            total: TimerState.longBreakDuration,
            sessionsCompleted: completed,
            isRunning: true,
          );
        } else {
          _state = _state.copyWith(
            phase: TimerPhase.shortBreak,
            remaining: TimerState.shortBreakDuration,
            total: TimerState.shortBreakDuration,
            sessionsCompleted: completed,
            isRunning: true,
          );
        }
        onBreakStart?.call();
        break;

      case TimerPhase.shortBreak:
      case TimerPhase.longBreak:
        _state = _state.copyWith(
          phase: TimerPhase.work,
          remaining: TimerState.workDuration,
          total: TimerState.workDuration,
          isRunning: true,
        );
        onWorkStart?.call();
        break;

      case TimerPhase.idle:
        return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  /// Log the just-completed phase to the database and refresh stats.
  Future<void> _logCompletedPhase() async {
    if (_state.phase == TimerPhase.idle) return;

    await _sessionDao.insertSession(
      phase: _state.phase.name,
      durationSeconds: _state.total.inSeconds,
      sessionsCompleted: _state.sessionsCompleted,
    );
    // Refresh cached stats
    await _loadStats();
  }

  /// Get all session history.
  Future<List<Map<String, dynamic>>> getSessionHistory() async {
    return _sessionDao.getAllSessions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
