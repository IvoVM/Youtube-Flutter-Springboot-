import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/register_models.dart';
import '../../domain/repositories/register_repository.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({required RegisterRepository repository})
      : _repository = repository,
        super(const RegisterInitial()) {
    on<RegisterSubmitted>(_onSubmitted);
  }

  final RegisterRepository _repository;

  Future<void> _onSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(const RegisterLoading());

    final result = await _repository.register(
      RegisterRequest(
        email: event.email,
        password: event.password,
        name: event.name,
      ),
    );

    if (result.ok) {
      final token = result.accessToken;
      final id = result.userId;
      final email = result.userEmail;
      if (token != null && id != null && email != null) {
        emit(
          RegisterSuccess(
            message: result.message ?? 'Cuenta creada',
            accessToken: token,
            userId: id,
            userEmail: email,
          ),
        );
      } else {
        emit(RegisterFailure(
          result.message ?? 'Respuesta del servidor incompleta',
        ));
      }
    } else {
      emit(RegisterFailure(result.message ?? 'Error'));
    }

    emit(const RegisterInitial());
  }

  @override
  Future<void> close() {
    _repository.dispose();
    return super.close();
  }
}
