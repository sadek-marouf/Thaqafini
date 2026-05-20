import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ExerciseModel.dart';


class ExerciseRepository {
  final _firestore = FirebaseFirestore.instance;
  final String collection = "Exercises";

  Future<List<ExerciseModel>> fetchExercises() async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs
        .map((doc) =>
        ExerciseModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> addExercise(ExerciseModel exercise) async {
    await _firestore.collection(collection).add(exercise.toMap());
  }

  Future<void> updateExercise(ExerciseModel exercise) async {
    await _firestore
        .collection(collection)
        .doc(exercise.id)
        .update(exercise.toMap());
  }

  Future<void> deleteExercise(String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }
}