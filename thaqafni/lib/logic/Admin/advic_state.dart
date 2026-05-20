part of 'advic_bloc.dart';

@immutable
abstract class AdviceState {}

class AdviceInitial extends AdviceState {}

class AdviceLoading extends AdviceState {}

class AdvicesLoaded extends AdviceState {
  final List<AdviceModel> advices;
  AdvicesLoaded(this.advices);
}

class AdviceError extends AdviceState {
  final String message;
  AdviceError(this.message);
}