part of 'vaccine_bloc.dart';

@immutable
abstract class VaccineState {}

class VaccineInitial extends VaccineState {}

class VaccineLoading extends VaccineState {}

class VaccinesLoaded extends VaccineState {

  final List<VaccineModel> vaccines;

  VaccinesLoaded(this.vaccines);
}

class VaccineError extends VaccineState {

  final String error;

  VaccineError(this.error);
}
class VaccineAddedSuccess extends VaccineState {}