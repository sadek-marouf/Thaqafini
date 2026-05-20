part of 'health_bloc.dart';

@immutable
sealed class HealthState {}
final class HealthInitial extends HealthState {}
class HealthLoading extends HealthState {}
class HealthSuccess extends HealthState {}
class HealthError extends HealthState {
  final String message;
  HealthError({required this.message});
}

class AdviceLoaded extends HealthState {
  final String advice;
  AdviceLoaded(this.advice);
}