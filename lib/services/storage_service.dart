import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

/// Centralized persistence service for all app data.
class StorageService extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _initialized = false;

  bool get initialized => _initialized;

  // ── Theme ──────────────────────────────────────────────────────────────────
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _prefs.setBool('is_dark_mode', _isDarkMode);
    notifyListeners();
  }

  // ── Profile ────────────────────────────────────────────────────────────────
  String _playerName = 'Player One';
  String _playerEmail = '';
  int _totalXp = 0;
  int _stepGoal = 8000;
  int _level = 1;
  String get playerName => _playerName;
  String get playerEmail => _playerEmail;
  int get totalXp => _totalXp;
  int get stepGoal => _stepGoal;
  int get level => _level;

  void setPlayerName(String name) {
    _playerName = name;
    _prefs.setString('player_name', name);
    notifyListeners();
  }

  void setStepGoal(int goal) {
    _stepGoal = goal;
    _prefs.setInt('step_goal', goal);
    notifyListeners();
  }

  void addXp(int xp) {
    int oldLevel = _level;
    _totalXp += xp;
    _prefs.setInt('total_xp', _totalXp);
    
    // Level calculation: level = sqrt(xp/100) + 1
    _level = (xpToLevel(_totalXp)).floor();
    _prefs.setInt('player_level', _level);

    if (_level > oldLevel) {
      // LEVEL UP!
      NotificationService.showNotification(
        id: 99,
        title: 'LEVEL UP!',
        body: 'Congratulations! You reached Level $_level. You are getting stronger!',
      );
    }
    
    notifyListeners();
  }

  double xpToLevel(int xp) => (xp / 500) + 1;

  String get rank {
    if (_level < 5) return 'E-RANK';
    if (_level < 15) return 'D-RANK';
    if (_level < 30) return 'C-RANK';
    if (_level < 50) return 'B-RANK';
    if (_level < 80) return 'A-RANK';
    return 'S-RANK';
  }

  int get xpForNextLevel {
    return (_level) * 500;
  }

  double get levelProgress {
    int currentLevelBaseXp = (_level - 1) * 500;
    int xpInCurrentLevel = _totalXp - currentLevelBaseXp;
    return (xpInCurrentLevel / 500).clamp(0.0, 1.0);
  }

  // ── Daily Sensor Data ──────────────────────────────────────────────────────
  int _steps = 0;
  double _calories = 0;
  double _distanceKm = 0;
  int _activeSeconds = 0;

  int get steps => _steps;
  double get calories => _calories;
  double get distanceKm => _distanceKm;
  int get activeSeconds => _activeSeconds;

  void updateDailyData({
    required int steps,
    required double calories,
    required double distanceKm,
    required int activeSeconds,
  }) {
    int oldSteps = _steps;
    _steps = steps;
    _calories = calories;
    _distanceKm = distanceKm;
    _activeSeconds = activeSeconds;
    _saveDailyData();

    // Notify goal completion
    if (oldSteps < _stepGoal && _steps >= _stepGoal) {
      NotificationService.showNotification(
        id: 100,
        title: 'GOAL REACHED!',
        body: 'Amazing! You crushed your daily goal of $_stepGoal steps!',
      );
      addXp(100); // Bonus XP for reaching goal
    }
  }

  Future<void> _saveDailyData() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await _prefs.setString('data_date', today);
    await _prefs.setInt('steps_today', _steps);
    await _prefs.setDouble('calories_today', _calories);
    await _prefs.setDouble('distance_today', _distanceKm);
    await _prefs.setInt('active_seconds_today', _activeSeconds);
  }

  // ── Workout History ────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _workoutHistory = [];
  List<Map<String, dynamic>> get workoutHistory => _workoutHistory;

  void addWorkoutToHistory(Map<String, dynamic> workout) {
    _workoutHistory.insert(0, workout);
    if (_workoutHistory.length > 50) _workoutHistory.removeLast();
    _prefs.setString('workout_history', jsonEncode(_workoutHistory));
    addXp(50);
    notifyListeners();
  }

  // ── 7-Day History ──────────────────────────────────────────────────────────
  List<Map<String, dynamic>> get weekHistory {
    final today = DateTime.now();
    final todayStr = today.toIso8601String().substring(0, 10);
    final savedHistory = _prefs.getString('daily_history');
    Map<String, dynamic> historyMap = {};
    if (savedHistory != null) {
      try {
        historyMap = Map<String, dynamic>.from(jsonDecode(savedHistory));
      } catch (_) {}
    }
    historyMap[todayStr] = {
      'steps': _steps,
      'calories': _calories.toStringAsFixed(0),
      'km': _distanceKm.toStringAsFixed(2),
    };
    _prefs.setString('daily_history', jsonEncode(historyMap));

    return List.generate(7, (i) {
      final d = today.subtract(Duration(days: i));
      final key = d.toIso8601String().substring(0, 10);
      if (historyMap.containsKey(key)) {
        final entry = historyMap[key];
        return {
          'date': d,
          'steps': entry['steps'] is int ? entry['steps'] : int.tryParse(entry['steps'].toString()) ?? 0,
          'calories': entry['calories'].toString(),
          'km': entry['km'].toString(),
        };
      }
      return {
        'date': d,
        'steps': 0,
        'calories': '0',
        'km': '0.00',
      };
    });
  }

  // ── Notifications ──────────────────────────────────────────────────────────
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;
  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    _prefs.setBool('notifications_enabled', _notificationsEnabled);
    notifyListeners();
  }

  // ── Initialize ─────────────────────────────────────────────────────────────
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    _isDarkMode = _prefs.getBool('is_dark_mode') ?? false;
    _playerName = _prefs.getString('player_name') ?? 'Player One';
    _playerEmail = _prefs.getString('player_email') ?? '';
    _totalXp = _prefs.getInt('total_xp') ?? 0;
    _level = _prefs.getInt('player_level') ?? 1;
    _stepGoal = _prefs.getInt('step_goal') ?? 8000;

    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = _prefs.getString('data_date') ?? '';
    if (savedDate == today) {
      _steps = _prefs.getInt('steps_today') ?? 0;
      _calories = _prefs.getDouble('calories_today') ?? 0;
      _distanceKm = _prefs.getDouble('distance_today') ?? 0;
      _activeSeconds = _prefs.getInt('active_seconds_today') ?? 0;
    } else {
      if (savedDate.isNotEmpty) {
        final prevSteps = _prefs.getInt('steps_today') ?? 0;
        final prevCal = _prefs.getDouble('calories_today') ?? 0;
        final prevDist = _prefs.getDouble('distance_today') ?? 0;
        if (prevSteps > 0) {
          final savedHistory = _prefs.getString('daily_history');
          Map<String, dynamic> historyMap = {};
          if (savedHistory != null) {
            try { historyMap = Map<String, dynamic>.from(jsonDecode(savedHistory)); } catch (_) {}
          }
          historyMap[savedDate] = {
            'steps': prevSteps,
            'calories': prevCal.toStringAsFixed(0),
            'km': prevDist.toStringAsFixed(2),
          };
          await _prefs.setString('daily_history', jsonEncode(historyMap));
        }
      }
      _steps = 0;
      _calories = 0;
      _distanceKm = 0;
      _activeSeconds = 0;
      await _prefs.setString('data_date', today);
    }

    final wh = _prefs.getString('workout_history');
    if (wh != null) {
      try {
        _workoutHistory = List<Map<String, dynamic>>.from(
          (jsonDecode(wh) as List).map((e) => Map<String, dynamic>.from(e)),
        );
      } catch (_) {}
    }

    _notificationsEnabled = _prefs.getBool('notifications_enabled') ?? true;

    _initialized = true;
    notifyListeners();
  }

  void syncLocalFromCloud(Map<String, dynamic> data) {
    _playerName = data['name'] ?? _playerName;
    _playerEmail = data['email'] ?? _playerEmail;
    _totalXp = data['xp'] ?? _totalXp;
    _level = data['level'] ?? _level;
    _stepGoal = data['step_goal'] ?? _stepGoal;
    
    if (data['workout_history'] != null) {
      _workoutHistory = List<Map<String, dynamic>>.from(data['workout_history']);
    }

    _prefs.setString('player_name', _playerName);
    _prefs.setString('player_email', _playerEmail);
    _prefs.setInt('total_xp', _totalXp);
    _prefs.setInt('player_level', _level);
    _prefs.setInt('step_goal', _stepGoal);
    _prefs.setString('workout_history', jsonEncode(_workoutHistory));
    
    notifyListeners();
  }

  Future<void> clearLocalData() async {
    await _prefs.clear();
    await init(); // Re-init with defaults
    notifyListeners();
  }
}
