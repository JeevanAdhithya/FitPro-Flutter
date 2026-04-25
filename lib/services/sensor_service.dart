import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:geolocator/geolocator.dart';
import 'storage_service.dart';

class SensorService extends ChangeNotifier {
  final StorageService _storage;

  // ─── State ───────────────────────────────────────────────────────────────
  int _steps = 0;
  double _calories = 0;
  double _distanceKm = 0;
  double _speedKmh = 0;
  Duration _activeDuration = Duration.zero;
  String _status = 'Idle';
  bool _isDemoMode = false;
  bool _isTracking = false;

  // internal
  int _initialStepCount = -1;
  int _savedStepsAtSessionStart = 0;
  int _savedActiveSecondsAtSessionStart = 0;
  DateTime? _sessionStart;
  Position? _lastPosition;
  StreamSubscription<StepCount>? _stepSub;
  StreamSubscription<Position>? _gpsSub;
  Timer? _demoTimer;
  Timer? _durationTimer;
  final _rng = Random();

  // ─── Getters ──────────────────────────────────────────────────────────────
  int get steps => _steps;
  int get stepGoal => _storage.stepGoal;
  double get calories => _calories;
  double get distanceKm => _distanceKm;
  double get speedKmh => _speedKmh;
  Duration get activeDuration => _activeDuration;
  String get status => _status;
  bool get isDemoMode => _isDemoMode;
  bool get isTracking => _isTracking;
  double get progress => (_steps / _storage.stepGoal).clamp(0.0, 1.0);

  SensorService(this._storage) {
    _loadSavedData();
  }

  // ─── Persistence ─────────────────────────────────────────────────────────
  void _loadSavedData() {
    _steps = _storage.steps;
    _calories = _storage.calories;
    _distanceKm = _storage.distanceKm;
    _activeDuration = Duration(seconds: _storage.activeSeconds);
    if (_steps > 0) {
      _status = 'Resumed';
    }
    notifyListeners();
  }

  void _saveToStorage() {
    _storage.updateDailyData(
      steps: _steps,
      calories: _calories,
      distanceKm: _distanceKm,
      activeSeconds: _activeDuration.inSeconds,
    );
  }

  // ─── Tracking Control ────────────────────────────────────────────────────
  Future<void> startTracking() async {
    if (_isTracking) return;
    _isTracking = true;
    _sessionStart = DateTime.now();
    _status = 'Active';
    _savedStepsAtSessionStart = _steps;
    _savedActiveSecondsAtSessionStart = _activeDuration.inSeconds;

    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sessionStart != null) {
        final sessionDuration = DateTime.now().difference(_sessionStart!);
        _activeDuration = Duration(seconds: _savedActiveSecondsAtSessionStart + sessionDuration.inSeconds);
        _saveToStorage();
        notifyListeners();
      }
    });

    if (_isDemoMode) {
      _startDemoMode();
    } else {
      await _startRealSensors();
    }
    notifyListeners();
  }

  void stopTracking() {
    _isTracking = false;
    _status = 'Paused';
    _stepSub?.cancel();
    _gpsSub?.cancel();
    _demoTimer?.cancel();
    _durationTimer?.cancel();
    _initialStepCount = -1;
    _saveToStorage();
    // Award XP for tracking session
    if (_steps > _savedStepsAtSessionStart) {
      final newSteps = _steps - _savedStepsAtSessionStart;
      _storage.addXp((newSteps / 100).round().clamp(1, 50));
    }
    notifyListeners();
  }

  void toggleDemoMode() {
    _isDemoMode = !_isDemoMode;
    if (_isTracking) {
      stopTracking();
      startTracking();
    }
    notifyListeners();
  }

  // ─── Demo Mode ───────────────────────────────────────────────────────────
  void _startDemoMode() {
    _demoTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      final newSteps = _rng.nextInt(5) + 1;
      _steps += newSteps;
      _calories = _steps * 0.04;
      _distanceKm = _steps * 0.0008;
      _speedKmh = 4.5 + _rng.nextDouble() * 3;
      _saveToStorage();
      notifyListeners();
    });
  }

  // ─── Real Sensors ─────────────────────────────────────────────────────────
  Future<void> _startRealSensors() async {
    // Pedometer
    try {
      _stepSub = Pedometer.stepCountStream.listen(
        (event) {
          if (_initialStepCount == -1) {
            _initialStepCount = event.steps;
          }
          final sessionSteps = event.steps - _initialStepCount;
          _steps = _savedStepsAtSessionStart + sessionSteps;
          _calories = _steps * 0.04;
          // Only update distance from pedometer if GPS isn't providing it
          if (_lastPosition == null) {
            _distanceKm = _steps * 0.0008;
          }
          _saveToStorage();
          notifyListeners();
        },
        onError: (_) {
          // Pedometer unavailable - fall back to demo-like simulation for steps
          // Keep tracking but show zero pedometer steps
        },
      );
    } catch (_) {}

    // GPS
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      const settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      );
      _gpsSub = Geolocator.getPositionStream(locationSettings: settings).listen(
        (pos) {
          if (_lastPosition != null) {
            final dist = Geolocator.distanceBetween(
              _lastPosition!.latitude,
              _lastPosition!.longitude,
              pos.latitude,
              pos.longitude,
            );
            _distanceKm += dist / 1000;
          }
          _speedKmh = pos.speed * 3.6;
          if (_speedKmh < 0) _speedKmh = 0;
          _lastPosition = pos;
          _saveToStorage();
          notifyListeners();
        },
        onError: (_) {},
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    _gpsSub?.cancel();
    _demoTimer?.cancel();
    _durationTimer?.cancel();
    super.dispose();
  }
}
