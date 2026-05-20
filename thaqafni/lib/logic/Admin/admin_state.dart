part of 'admin_bloc.dart';

@immutable
abstract class AdminState {}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class UsersLoaded extends AdminState {
  final List<UserRegistrationModel> doctors;
  final List<UserRegistrationModel> pregnantWomen;

  UsersLoaded({
    this.doctors = const [],
    this.pregnantWomen = const [],
  });
}

class AdminError extends AdminState {
  final String message;

  AdminError(this.message);
}