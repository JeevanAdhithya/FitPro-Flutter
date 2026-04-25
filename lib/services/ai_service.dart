import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';

class AiService extends ChangeNotifier {
  String _quest = '';
  String _coachAdvice = '';
  bool _isLoadingQuest = false;
  bool _isLoadingAdvice = false;
  bool _isQuestCompleted = false;
  String? _lastError;

  String get quest => _quest;
  String get coachAdvice => _coachAdvice;
  bool get isLoadingQuest => _isLoadingQuest;
  bool get isLoadingAdvice => _isLoadingAdvice;
  bool get isQuestCompleted => _isQuestCompleted;
  String? get lastError => _lastError;

  AiService() {
    _loadCachedQuest();
  }

  Future<void> _loadCachedQuest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final cachedDate = prefs.getString('quest_date') ?? '';

      // Only load if the cached quest is from today
      if (cachedDate == today) {
        _quest = prefs.getString('cached_quest') ?? '';
        _isQuestCompleted = prefs.getBool('quest_completed_$today') ?? false;
      } else {
        _quest = '';
        _isQuestCompleted = false;
      }
      
      _coachAdvice = prefs.getString('cached_advice') ?? '';
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cached quest: $e');
    }
  }

  Future<void> generateDailyQuest({
    required String weatherCondition,
    required double tempC,
    bool forceRefresh = false,
  }) async {
    if (_isLoadingQuest) return;

    final today = DateTime.now().toIso8601String().substring(0, 10);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedDate = prefs.getString('quest_date') ?? '';

      // If we already have a quest for today and not forcing refresh, skip
      if (!forceRefresh && cachedDate == today && _quest.isNotEmpty) {
        debugPrint('Quest already exists for today. Skipping Gemini request.');
        return;
      }

      _isLoadingQuest = true;
      _lastError = null;
      notifyListeners();

      final model = GenerativeModel(
        model: Env.geminiModel, 
        apiKey: Env.geminiApiKey,
      );

      final prompt = '''
        You are the "System" from Solo Leveling. Create a daily fitness quest for a player.
        The current weather is $weatherCondition with a temperature of ${tempC.toStringAsFixed(1)}°C.
        The quest should be immersive, slightly demanding, and themed around the weather.
        Format it like a system notification:
        [DAILY QUEST: NAME]
        - Requirement 1
        - Requirement 2
        - Penalty for failure: [Something dramatic]
        Keep it concise (max 60 words).
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      if (response.text != null && response.text!.isNotEmpty) {
        _quest = response.text!.trim();
        await prefs.setString('cached_quest', _quest);
        await prefs.setString('quest_date', today);
      } else {
        throw Exception('Empty response from Gemini');
      }
    } catch (e) {
      debugPrint('Error generating quest: $e');
      _lastError = e.toString();
      if (_quest.isEmpty) {
        _quest = "Quest generation failed. The System is rebooting. Just walk 10,000 steps today!";
      }
    } finally {
      _isLoadingQuest = false;
      notifyListeners();
    }
  }

  Future<void> generateCoachAdvice({
    required int steps,
    required int stepGoal,
    required double calories,
  }) async {
    if (_isLoadingAdvice) return;
    
    _isLoadingAdvice = true;
    _lastError = null;
    notifyListeners();

    try {
      final model = GenerativeModel(model: Env.geminiModel, apiKey: Env.geminiApiKey);
      final prompt = '''
        You are a harsh but supportive fitness coach.
        The player has done $steps steps today out of a goal of $stepGoal.
        They have burned ${calories.toStringAsFixed(0)} calories.
        Give them a 2-sentence piece of advice or motivation. Be direct.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      if (response.text != null && response.text!.isNotEmpty) {
        _coachAdvice = response.text!.trim();
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_advice', _coachAdvice);
      } else {
        throw Exception('Empty response from Gemini');
      }
    } catch (e) {
      debugPrint('Error generating advice: $e');
      _lastError = e.toString();
      if (_coachAdvice.isEmpty) {
        _coachAdvice = "Stop making excuses and start moving. Your potential is waiting.";
      }
    } finally {
      _isLoadingAdvice = false;
      notifyListeners();
    }
  }

  Future<void> completeQuest() async {
    if (_isQuestCompleted || _quest.isEmpty) return;
    
    _isQuestCompleted = true;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('quest_completed_$today', true);
    notifyListeners();
  }
}

