import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._repository);

  final AuthRepository _repository;

  String? _email;
  bool _isLoading = true;

  String? get email => _email;
  bool get isLoading => _isLoading;

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();

    _email = await _repository.getSavedEmail();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    _email = null;
    notifyListeners();
  }
}
