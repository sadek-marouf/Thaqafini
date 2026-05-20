import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/ExerciseModel.dart';
import '../../repositories/Exercise_repo.dart';

part 'exercise_event.dart';
part 'exercise_state.dart';

class ExerciseBloc extends Bloc<ExerciseEvent, ExerciseState> {
  final ExerciseRepository repository;

  ExerciseBloc(this.repository) : super(ExerciseInitial()) {

    on<FetchExercises>((event, emit) async {
      emit(ExerciseLoading());
      final data = await repository.fetchExercises();
      emit(ExercisesLoaded(data));
    });

    on<AddExercise>((event, emit) async {
      await repository.addExercise(event.exercise);
      add(FetchExercises());
    });

    on<UpdateExercise>((event, emit) async {
      await repository.updateExercise(event.exercise);
      add(FetchExercises());
    });

    on<DeleteExercise>((event, emit) async {
      await repository.deleteExercise(event.id);
      add(FetchExercises());
    });
  }
}