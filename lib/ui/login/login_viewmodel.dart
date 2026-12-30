import 'package:flutter/foundation.dart';

import '../../core/result/result.dart';
import '../../data/repositories/auth_repository.dart';

/// Managing state and business logic for the Login screen.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel(this._repository);

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  String? _token;
  bool _isSuccess = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;
  bool get isSuccess => _isSuccess;
  bool get hasError => _errorMessage != null;

  /// Perform login validation and call [AuthRepository].
  Future<bool> login(String email, String password) async {
    final String cleanEmail = email.trim();
    final String cleanPassword = password.trim();

    if (cleanEmail.isEmpty) {
      _errorMessage = 'Please enter your email address.';
      notifyListeners();
      return false;
    }

    if (!cleanEmail.contains('@')) {
      _errorMessage = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }

    if (cleanPassword.isEmpty) {
      _errorMessage = 'Please enter your password.';
      notifyListeners();
      return false;
    }

    if (cleanPassword.length < 6) {
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      final Result<String> result = await _repository.login(
        cleanEmail,
        cleanPassword,
      );

      if (result.isSuccess) {
        _token = result.data;
        _isSuccess = true;
        _errorMessage = null;
      } else {
        _token = null;
        _isSuccess = false;
        _errorMessage = result.message;
      }
    } catch (_) {
      _token = null;
      _isSuccess = false;
      _errorMessage = 'Something went wrong. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _isSuccess;
  }

  /// Clear error message when user starts re-typing or interacting.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Check if a saved auth token exists in local storage.
  Future<String?> checkSavedToken() async {
    try {
      _token = await _repository.getToken();
      if (_token != null && _token!.isNotEmpty) {
        _isSuccess = true;
      }
    } catch (_) {
      _token = null;
    }
    notifyListeners();
    return _token;
  }
}
