part of 'growth_bloc.dart';

@immutable
abstract class GrowthEvent {}

class WatchGrowthHistoryEvent extends GrowthEvent {

  final String babyId;

  WatchGrowthHistoryEvent(this.babyId);
}

class AddGrowthRecordEvent extends GrowthEvent {

  final String babyId;
  final GrowthRecord record;

  AddGrowthRecordEvent(this.babyId, this.record);
}