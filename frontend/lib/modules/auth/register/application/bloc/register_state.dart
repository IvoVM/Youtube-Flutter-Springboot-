part of 'register_bloc.dart';

sealed class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object?> get props => [];
}

final class RegisterInitial extends RegisterState {
  const RegisterInitial();
}

final class RegisterLoading extends RegisterState {
  const RegisterLoading();
}

final class RegisterSuccess extends RegisterState {
  const RegisterSuccess({
    required this.message,
    required this.accessToken,
    required this.userId,
    required this.userEmail,
  });

  final String message;
  final String accessToken;
  final int userId;
  final String userEmail;

  @override
  List<Object?> get props => [message, accessToken, userId, userEmail];
}

final class RegisterFailure extends RegisterState {
  const RegisterFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
