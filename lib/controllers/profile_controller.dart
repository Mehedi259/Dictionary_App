import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends ChangeNotifier {
  static const String _nameKey = 'profile_name';
  static const String _bioKey = 'profile_bio';
  static const String _dailyGoalKey = 'daily_goal';
  static const String _wordsLearnedTodayKey = 'words_learned_today';
  static const String _streakKey = 'streak_days';
  static const String _lastOpenedDateKey = 'last_opened_date';
  static const String _themeKey = 'is_dark_mode';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _soundKey = 'sound_enabled';
  static const String _totalLearnedKey = 'total_learned_all_time';

  String _name = 'Learner';
  String _bio = 'Vocabulary enthusiast 📚';
  int _dailyGoal = 10;
  int _wordsLearnedToday = 0;
  int _totalLearned = 0;
  int _streakDays = 0;
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;

  // ──────────────── Getters ────────────────
  String get name => _name;
  String get bio => _bio;
  int get dailyGoal => _dailyGoal;
  int get wordsLearned => _wordsLearnedToday;
  int get totalLearned => _totalLearned;
  int get streakDays => _streakDays;
  bool get isDarkMode => _isDarkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;

  double get goalProgress => _dailyGoal > 0
      ? (_wordsLearnedToday / _dailyGoal).clamp(0.0, 1.0)
      : 0.0;

  bool get isGoalReached => _wordsLearnedToday >= _dailyGoal;

  // ──────────────── Load & Streak Logic ────────────────
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey) ?? 'Learner';
    _bio = prefs.getString(_bioKey) ?? 'Vocabulary enthusiast 📚';
    _dailyGoal = prefs.getInt(_dailyGoalKey) ?? 10;
    _totalLearned = prefs.getInt(_totalLearnedKey) ?? 0;
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _soundEnabled = prefs.getBool(_soundKey) ?? true;

    // ─── Streak & Daily Reset Logic ───
    final today = _todayString();
    final lastOpened = prefs.getString(_lastOpenedDateKey) ?? '';

    if (lastOpened == today) {
      // Same day — restore today's count
      _wordsLearnedToday = prefs.getInt(_wordsLearnedTodayKey) ?? 0;
      _streakDays = prefs.getInt(_streakKey) ?? 0;
    } else if (lastOpened == _yesterday()) {
      // Yesterday → continue streak, reset today's count
      _wordsLearnedToday = 0;
      _streakDays = (prefs.getInt(_streakKey) ?? 0) + 1;
      await prefs.setInt(_streakKey, _streakDays);
      await prefs.setInt(_wordsLearnedTodayKey, 0);
      await prefs.setString(_lastOpenedDateKey, today);
    } else if (lastOpened.isEmpty) {
      // First ever launch
      _wordsLearnedToday = 0;
      _streakDays = 1;
      await prefs.setInt(_streakKey, 1);
      await prefs.setInt(_wordsLearnedTodayKey, 0);
      await prefs.setString(_lastOpenedDateKey, today);
    } else {
      // Missed day(s) → reset streak
      _wordsLearnedToday = 0;
      _streakDays = 1;
      await prefs.setInt(_streakKey, 1);
      await prefs.setInt(_wordsLearnedTodayKey, 0);
      await prefs.setString(_lastOpenedDateKey, today);
    }

    notifyListeners();
  }

  // ──────────────── Update Profile ────────────────
  Future<void> updateProfile({String? name, String? bio}) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null && name.isNotEmpty) {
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
    _dailyGoal = goal.clamp(1, 100);
    await prefs.setInt(_dailyGoalKey, _dailyGoal);
    notifyListeners();
  }

  // ──────────────── Words Learned ────────────────
  /// Call this when user marks a flashcard as "Got it!"
  Future<void> markWordLearned() async {
    final prefs = await SharedPreferences.getInstance();

    // Ensure today's date is updated (in case app was left open overnight)
    final today = _todayString();
    final lastOpened = prefs.getString(_lastOpenedDateKey) ?? today;
    if (lastOpened != today) {
      // New day — reset today's words count
      _wordsLearnedToday = 0;
      await prefs.setString(_lastOpenedDateKey, today);
    }

    _wordsLearnedToday++;
    _totalLearned++;
    await prefs.setInt(_wordsLearnedTodayKey, _wordsLearnedToday);
    await prefs.setInt(_totalLearnedKey, _totalLearned);
    notifyListeners();
  }

  // ──────────────── Settings Toggles ────────────────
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
    _wordsLearnedToday = 0;
    _totalLearned = 0;
    _streakDays = 1;
    await prefs.setInt(_wordsLearnedTodayKey, 0);
    await prefs.setInt(_totalLearnedKey, 0);
    await prefs.setInt(_streakKey, 1);
    notifyListeners();
  }

  // ──────────────── Date Helpers ────────────────
  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _yesterday() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
  }
}
