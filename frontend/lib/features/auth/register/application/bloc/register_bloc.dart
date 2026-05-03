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
        displayName: event.displayName,
      ),
    );

    if (result.ok) {
      emit(RegisterSuccess(result.message ?? 'Cuenta creada'));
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
