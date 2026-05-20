part of 'dietary_plan_bloc.dart';

@immutable
abstract class DietaryPlanEvent {}

class FetchPlansEvent extends DietaryPlanEvent {}

class AddPlanEvent extends DietaryPlanEvent {
  final DietaryPlanModel plan;
  AddPlanEvent(this.plan);
}

class UpdatePlanEvent extends DietaryPlanEvent {
  final DietaryPlanModel plan;
  UpdatePlanEvent(this.plan);
}

class DeletePlanEvent extends DietaryPlanEvent {
  final String planId;
  DeletePlanEvent(this.planId);
}