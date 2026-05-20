part of 'pregnancy_bloc.dart';

@immutable
abstract class PregnancyEvent {}

class FetchPregnancyLevels extends PregnancyEvent {}

class AddPregnancyLevel extends PregnancyEvent {
  final PregnancyLevelModel level;
  AddPregnancyLevel(this.level);
}

class UpdatePregnancyLevel extends PregnancyEvent {
  final String docId;
  final PregnancyLevelModel level;
  UpdatePregnancyLevel(this.docId, this.level);
}

class DeletePregnancyLevel extends PregnancyEvent {
  final String docId;
  DeletePregnancyLevel(this.docId);
}