import '../models/register_models.dart';

abstract interface class RegisterRepository {
  Future<RegisterResult> register(RegisterRequest request);

  void dispose();
}
