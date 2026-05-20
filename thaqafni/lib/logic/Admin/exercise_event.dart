part of 'exercise_bloc.dart';

@immutable
abstract class ExerciseEvent {}

class FetchExercises extends ExerciseEvent {}

class AddExercise extends ExerciseEvent {
  final ExerciseModel exercise;
  AddExercise(this.exercise);
}

class UpdateExercise extends ExerciseEvent {
  final ExerciseModel exercise;
  UpdateExercise(this.exercise);
}

class DeleteExercise extends ExerciseEvent {
  final String id;
  DeleteExercise(this.id);
}