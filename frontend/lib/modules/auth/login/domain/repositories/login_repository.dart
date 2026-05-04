import '../models/login_models.dart';

abstract interface class LoginRepository {
  Future<LoginResult> login(LoginRequest request);

  void dispose();
}
