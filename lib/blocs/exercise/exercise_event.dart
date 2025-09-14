import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/exercise.dart';

abstract class ExerciseEvent extends Equatable {
  const ExerciseEvent();

  @override
  List<Object> get props => [];
}

class LoadExercises extends ExerciseEvent {}

class AddExercise extends ExerciseEvent {
  final Exercise exercise;

  const AddExercise(this.exercise);

  @override
  List<Object> get props => [exercise];
}

class DeleteExercise extends ExerciseEvent {
  final Exercise exercise;

  const DeleteExercise(this.exercise);

  @override
  List<Object> get props => [exercise];
}

class UpdateExercise extends ExerciseEvent {
  final Exercise exercise;

  const UpdateExercise(this.exercise);

  @override
  List<Object> get props => [exercise];
}