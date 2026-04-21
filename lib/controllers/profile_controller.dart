import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends ChangeNotifier {
  static const String _nameKey = 'profile_name';
  static const String _bioKey = 'profile_bio';
  static const String _dailyGoalKey = 'daily_goal';
  static const String _wordsLearnedKey = 'words_learned';
  static const String _streakKey = 'streak_days';
  static const String _themeKey = 'is_dark_mode';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _soundKey = 'sound_enabled';

  String _name = 'Learner';
  String _bio = 'Vocabulary enthusiast 📚';
  int _dailyGoal = 10;
  int _wordsLearned = 0;
  int _streakDays = 0;
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;

  String get name => _name;
  String get bio => _bio;
  int get dailyGoal => _dailyGoal;
  int get wordsLearned => _wordsLearned;
  int get streakDays => _streakDays;
  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;

  // Progress percentage for today's goal
  double get goalProgress => (_wordsLearned / _dailyGoal).clamp(0.0, 1.0);

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey) ?? 'Learner';
    _bio = prefs.getString(_bioKey) ?? 'Vocabulary enthusiast 📚';
    _dailyGoal = prefs.getInt(_dailyGoalKey) ?? 10;
    _wordsLearned = prefs.getInt(_wordsLearnedKey) ?? 0;
    _streakDays = prefs.getInt(_streakKey) ?? 0;
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _soundEnabled = prefs.getBool(_soundKey) ?? true;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? bio}) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) {
      _name = name;
      await prefs.setString(_nameKey, name);
    }
    if (bio != null) {
      _bio = bio;
      await prefs.setString(_bioKey, bio);
    }
    notifyListeners();
  }

  Future<void> setDailyGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    _dailyGoal = goal;
    await prefs.setInt(_dailyGoalKey, goal);
    notifyListeners();
  }

  Future<void> incrementWordsLearned() async {
    final prefs = await SharedPreferences.getInstance();
    _wordsLearned++;
    await prefs.setInt(_wordsLearnedKey, _wordsLearned);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = value;
    await prefs.setBool(_themeKey, value);
    notifyListeners();
  }

  Future<void> toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = value;
    await prefs.setBool(_notificationsKey, value);
    notifyListeners();
  }

  Future<void> toggleSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = value;
    await prefs.setBool(_soundKey, value);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    _wordsLearned = 0;
    _streakDays = 0;
    await prefs.setInt(_wordsLearnedKey, 0);
    await prefs.setInt(_streakKey, 0);
    notifyListeners();
  }
}
