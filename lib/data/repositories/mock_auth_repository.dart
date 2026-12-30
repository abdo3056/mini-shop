import 'package:shared_preferences/shared_preferences.dart';

import '../../core/result/result.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'auth_email';

  @override
  Future<Result<String>> login(String email, String password) async {
    // Artificial network delay
    await Future<void>.delayed(const Duration(milliseconds: 800));

    final String cleanEmail = email.trim().toLowerCase();

    // Mock validation logic
    if (cleanEmail == 'test@example.com' && password == '123456') {
      const token = 'mock_jwt_token_123456';
      await _saveSession(token, cleanEmail);
      return const Result<String>.success(token);
    } else if (cleanEmail.contains('@') && password.length >= 6) {
      final token = 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}';
      await _saveSession(token, cleanEmail);
      return Result<String>.success(token);
    } else {
      return const Result<String>.failure(
        'Incorrect email or password. Please try again.',
      );
    }
  }

  Future<void> _saveSession(String token, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_emailKey, email);
    } catch (_) {
      // Catch native channel issues if shared_preferences isn't compiled into running app yet
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> getSavedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_emailKey);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_emailKey);
    } catch (_) {
      // Ignore
    }
  }
}
