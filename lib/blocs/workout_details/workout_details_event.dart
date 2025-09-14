import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/set.dart';

abstract class WorkoutDetailsEvent extends Equatable {
  const WorkoutDetailsEvent();

  @override
  List<Object> get props => [];
}

class LoadWorkoutDetails extends WorkoutDetailsEvent {
  final int workoutId;

  const LoadWorkoutDetails(this.workoutId);

  @override
  List<Object> get props => [workoutId];
}

class UpdateSet extends WorkoutDetailsEvent {
  final ExerciseSet set;

  const UpdateSet(this.set);

  @override
  List<Object> get props => [set];
}

class DeleteSet extends WorkoutDetailsEvent {
  final ExerciseSet set;

  const DeleteSet(this.set);

  @override
  List<Object> get props => [set];
}
