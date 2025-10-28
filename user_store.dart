import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserStore {
  // ---------------- User Management ----------------

  /// Register a new user
  static Future<void> saveUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', name);
    await prefs.setString('email', email);
    await prefs.setString('password', password);
    await prefs.setBool('loggedIn', true); // automatically logged in
  }

  /// Get stored user data
  static Future<Map<String, String>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString('name') ?? '',
      'email': prefs.getString('email') ?? '',
      'password': prefs.getString('password') ?? '',
    };
  }

  /// Login with email and password
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString('email');
    final storedPassword = prefs.getString('password');

    if (storedEmail == email && storedPassword == password) {
      await prefs.setBool('loggedIn', true);
      return true;
    }
    return false;
  }

  /// Check if the user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('loggedIn') ?? false;
  }

  /// Logout the user (keep registration data)
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loggedIn', false);
    // DO NOT remove name/email/password
  }

  // ---------------- Quiz History ----------------

  /// Save a completed quiz
  static Future<void> saveCompletedQuiz(Map<String, dynamic> quiz) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('quiz_history') ?? [];
    history.add(jsonEncode(quiz));
    await prefs.setStringList('quiz_history', history);
  }

  /// Get all completed quizzes
  static Future<List<Map<String, dynamic>>> getCompletedQuizzes() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('quiz_history') ?? [];
    return history.map((q) => jsonDecode(q) as Map<String, dynamic>).toList();
  }

  /// Clear quiz history
  static Future<void> clearQuizHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('quiz_history');
  }

  // ---------------- Leaderboard ----------------

  /// Save a score (updates if higher)
  static Future<void> saveScore(String name, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final scores = prefs.getStringList('leaderboard') ?? [];
    final parsed = scores.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();

    final existingIndex = parsed.indexWhere((u) => u['name'] == name);
    if (existingIndex >= 0) {
      if (score > parsed[existingIndex]['score']) {
        parsed[existingIndex]['score'] = score;
      }
    } else {
      parsed.add({'name': name, 'score': score});
    }

    await prefs.setStringList('leaderboard', parsed.map(jsonEncode).toList());
  }

  /// Get leaderboard sorted by score descending
  static Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final scores = prefs.getStringList('leaderboard') ?? [];
    final parsed = scores.map((s) => jsonDecode(s) as Map<String, dynamic>).toList();
    parsed.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    return parsed;
  }

  /// Clear leaderboard
  static Future<void> clearLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('leaderboard');
  }
}
