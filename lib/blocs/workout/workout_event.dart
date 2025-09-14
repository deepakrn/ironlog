import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:ironlog/data/models/workout.dart';

abstract class WorkoutEvent extends Equatable {
  const WorkoutEvent();

  @override
  List<Object> get props => [];
}

class LoadWorkouts extends WorkoutEvent {}

class AddWorkout extends WorkoutEvent {
  final Workout workout;
  final List<ExerciseSet> sets;

  const AddWorkout(this.workout, this.sets);

  @override
  List<Object> get props => [workout, sets];
}

class UpdateWorkout extends WorkoutEvent {
  final Workout workout;
  final List<ExerciseSet> sets;

  const UpdateWorkout(this.workout, this.sets);

  @override
  List<Object> get props => [workout, sets];
}

class DeleteWorkout extends WorkoutEvent {
  final Workout workout;

  const DeleteWorkout(this.workout);

  @override
  List<Object> get props => [workout];
}