part of 'pregnancy_bloc.dart';

@immutable
abstract class PregnancyState {}

class PregnancyInitial extends PregnancyState {}

class PregnancyLoading extends PregnancyState {}

class PregnancyLoaded extends PregnancyState {
  final List<PregnancyLevelModel> levels;
  PregnancyLoaded(this.levels);
}

class PregnancyError extends PregnancyState {
  final String message;
  PregnancyError(this.message);
}