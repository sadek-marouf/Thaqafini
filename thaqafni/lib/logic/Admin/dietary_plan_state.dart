part of 'dietary_plan_bloc.dart';

@immutable
abstract class DietaryPlanState {}

class PlanInitial extends DietaryPlanState {}

class PlanLoading extends DietaryPlanState {}

class PlansLoaded extends DietaryPlanState {
  final List<DietaryPlanModel> plans;
  PlansLoaded(this.plans);
}

class PlanOperationSuccess extends DietaryPlanState {}

class PlanError extends DietaryPlanState {
  final String message;
  PlanError(this.message);
}