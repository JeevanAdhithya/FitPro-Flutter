import 'dart:convert';
import 'dart:async';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';

class AuthService extends ChangeNotifier {
  Db? _db;
  DbCollection? _users;
  bool _isInitialized = false;
  String? _currentUser;
  bool _isLoading = false;
  Timer? _syncDebounce;

  bool get isInitialized => _isInitialized;
  String? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  AuthService() {
    init();
  }

  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      _db = await Db.create(Env.mongoUri);
      await _db!.open();
      _users = _db!.collection('Fit Pro');
      
      final prefs = await SharedPreferences.getInstance();
      _currentUser = prefs.getString('user_id');
      
      // If we have a user, ensure we are fully initialized before letting the UI proceed
      if (_currentUser != null) {
        // We don't have the storage instance here, so we just ensure the DB is ready
        // The FitProApp widget will handle the sync pull in its build/logic
      }
      
      // Delay to ensure everything is ready
      await Future.delayed(const Duration(milliseconds: 500));
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('MongoDB Init Error: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> login(String email, String password) async {
    if (!_isInitialized) await init();
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _users!.findOne(where.eq('email', email));
      if (user != null && user['password'] == _hashPassword(password)) {
        _currentUser = user['_id'].toString();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', _currentUser!);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Login Error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signup(String name, String email, String password) async {
    if (!_isInitialized) await init();
    _isLoading = true;
    notifyListeners();

    try {
      final existing = await _users!.findOne(where.eq('email', email));
      if (existing != null) {
        _isLoading = false;
        notifyListeners();
        return false; // User already exists
      }

      final userId = ObjectId().oid;
      final userData = {
        '_id': userId,
        'name': name,
        'email': email,
        'password': _hashPassword(password),
        'created_at': DateTime.now().toIso8601String(),
        'xp': 0,
        'level': 1,
        'step_goal': 10000,
        'total_steps': 0,
      };
      
      await _users!.insert(userData);

      _currentUser = userId;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _currentUser!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Signup Error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> syncUserData(Map<String, dynamic> data) async {
    if (!_isInitialized || _currentUser == null) return;
    
    // Debounce sync to prevent too many requests (Rate limiting)
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(seconds: 3), () async {
      try {
        await _users!.updateOne(
          where.eq('_id', _currentUser),
          modify.set('xp', data['xp'])
                .set('level', data['level'])
                .set('step_goal', data['step_goal'])
                .set('workout_history', data['workout_history']),
          upsert: true,
        );
        debugPrint('Synced User Data to MongoDB (Debounced)');
      } catch (e) {
        debugPrint('Sync Error: $e');
      }
    });
  }

  Future<Map<String, dynamic>?> getUserData() async {
    if (!_isInitialized || _currentUser == null) return null;
    try {
      return await _users!.findOne(where.eq('_id', _currentUser));
    } catch (e) {
      debugPrint('Get Data Error: $e');
      return null;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    notifyListeners();
  }

  @override
  void dispose() {
    _db?.close();
    super.dispose();
  }
}
