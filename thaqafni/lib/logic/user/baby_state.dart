part of 'baby_bloc.dart';

@immutable
abstract class BabyState {}

class BabyInitial extends BabyState {}

class BabyLoading extends BabyState {}

class BabiesLoaded extends BabyState {
  final List<BabyModel> babies;

  BabiesLoaded(this.babies);
}

class BabyOperationSuccess extends BabyState {
  final String message;

  BabyOperationSuccess(this.message);
}

class BabyError extends BabyState {
  final String error;

  BabyError(this.error);
}