import '../../core/result/result.dart';

abstract class AuthRepository {
  Future<Result<String>> login(String email, String password);
  Future<String?> getToken();
  Future<String?> getSavedEmail();
  Future<void> logout();
}
