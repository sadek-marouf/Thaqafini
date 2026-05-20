part of 'register_bloc.dart';

@immutable
sealed class RegisterState {}

final class RegisterInitial extends RegisterState {}

class RegisterLoading extends RegisterState{}
class RegisterSuccess extends RegisterState{
  final String role;
  RegisterSuccess({required this.role});
}
class RegisterError extends RegisterState{
  final String  message ;
  RegisterError({required this.message});
}