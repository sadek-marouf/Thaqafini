part of 'vaccine_bloc.dart';

@immutable
abstract class VaccineEvent {}

class WatchVaccinesEvent extends VaccineEvent {

  final String babyId;

  WatchVaccinesEvent(this.babyId);
}

class AddVaccineEvent extends VaccineEvent {
  final String babyId;
  final VaccineModel vaccine;
  final DateTime reminderDateTime;

  AddVaccineEvent({
    required this.babyId,
    required this.vaccine,
    required this.reminderDateTime,
  });
}
class DeleteVaccineEvent extends VaccineEvent {
  final String babyId;
  final String vaccineId;

  DeleteVaccineEvent({required this.babyId, required this.vaccineId});
}