import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/DietaryPlanModel.dart';
import '../../repositories/DietaryPlan_repo.dart';


part 'dietary_plan_event.dart';
part 'dietary_plan_state.dart';

class DietaryPlanBloc extends Bloc<DietaryPlanEvent, DietaryPlanState> {
  final DietaryPlanRepository repository;

  DietaryPlanBloc({required this.repository}) : super(PlanInitial()) {

    on<FetchPlansEvent>((event, emit) async {
      emit(PlanLoading());
      try {
        final plans = await repository.fetchAllPlans();
        emit(PlansLoaded(plans));
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    });

    on<AddPlanEvent>((event, emit) async {
      emit(PlanLoading());
      try {
        await repository.addPlan(event.plan);
        emit(PlanOperationSuccess());
        add(FetchPlansEvent());
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    });

    on<UpdatePlanEvent>((event, emit) async {
      emit(PlanLoading());
      try {
        await repository.updatePlan(event.plan);
        emit(PlanOperationSuccess());
        add(FetchPlansEvent());
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    });

    on<DeletePlanEvent>((event, emit) async {
      emit(PlanLoading());
      try {
        await repository.deletePlan(event.planId);
        emit(PlanOperationSuccess());
        add(FetchPlansEvent());
      } catch (e) {
        emit(PlanError(e.toString()));
      }
    });
  }
}