part of 'health_bloc.dart';

@immutable
sealed class HealthEvent {}

class OnAddRecord extends HealthEvent {
  final int age, systolic, diastolic, heartRate, numberOfChildren;
  final double bs, temp, weight, height;
  final String  pregnancyDates;

  OnAddRecord({
    required this.age, required this.systolic, required this.diastolic,
    required this.bs, required this.temp, required this.heartRate,
    required this.weight, required this.height,

    required this.numberOfChildren, required this.pregnancyDates,
  });
}
class OnUpdateProfile extends HealthEvent {
  final double weight;
  final int numberOfChildren;


  OnUpdateProfile({
    required this.weight,
    required this.numberOfChildren,

  });
}

class OnUploadOnlyDocument extends HealthEvent {
  final File file;
  final String note;
  OnUploadOnlyDocument({required this.file, required this.note});
}

class OnAddGeneticRecord extends HealthEvent {
  final int age, familyHistory;
  final double hemoglobin, fetalHemoglobin, sweatChloride, sickledRbcPercent;

  OnAddGeneticRecord({
    required this.age, required this.familyHistory,
    required this.hemoglobin, required this.fetalHemoglobin,
    required this.sweatChloride, required this.sickledRbcPercent,
  });
}
class OnGetRandomAdvice extends HealthEvent {}