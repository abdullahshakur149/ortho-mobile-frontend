import 'package:orthorec/features/auth/models/user_model.dart';

abstract class AuthRepository {
  Future<User> login(String email, String password);
  Future<User> signup(String name, String email, String password, String role);
  Future<void> logout();
  Future<User?> getCurrentUser();
}
