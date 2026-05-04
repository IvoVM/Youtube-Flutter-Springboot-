import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/auth/auth_user.dart';
import '../../domain/models/login_models.dart';
import '../../domain/repositories/login_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginRepository repository})
      : _repository = repository,
        super(const LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginRepository _repository;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginLoading());

    final result = await _repository.login(
      LoginRequest(
        email: event.email,
        password: event.password,
      ),
    );

    if (result.ok) {
      final token = result.accessToken;
      final map = result.userJson;
      if (token != null && map != null) {
        try {
          final user = AuthUser.fromLoginUserJson(map);
          emit(LoginSuccess(
            message: result.message ?? 'Sesión iniciada',
            accessToken: token,
            user: user,
          ));
        } catch (_) {
          emit(const LoginFailure('Respuesta del servidor incompleta'));
        }
      } else {
        emit(const LoginFailure('Respuesta del servidor incompleta'));
      }
    } else {
      emit(LoginFailure(result.message ?? 'Error'));
    }

    emit(const LoginInitial());
  }

  @override
  Future<void> close() {
    _repository.dispose();
    return super.close();
  }
}
