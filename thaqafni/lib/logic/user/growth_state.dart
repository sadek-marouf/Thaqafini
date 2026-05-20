part of 'growth_bloc.dart';

@immutable
abstract class GrowthState {}

class GrowthInitial extends GrowthState {}

class GrowthLoading extends GrowthState {}

class GrowthLoaded extends GrowthState {

  final BabyModel baby;
  final List<GrowthRecord> records;

  GrowthLoaded(this.baby, this.records);
}

class GrowthError extends GrowthState {

  final String error;

  GrowthError(this.error);
}