import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/set.dart';

abstract class WorkoutDetailsState extends Equatable {
  const WorkoutDetailsState();

  @override
  List<Object> get props => [];
}

class WorkoutDetailsInitial extends WorkoutDetailsState {}

class WorkoutDetailsLoading extends WorkoutDetailsState {}

class WorkoutDetailsLoaded extends WorkoutDetailsState {
  final List<ExerciseSet> sets;
  final Map<int, Exercise> exercises;

  const WorkoutDetailsLoaded(this.sets, this.exercises);

  @override
  List<Object> get props => [sets, exercises];
}

class WorkoutDetailsError extends WorkoutDetailsState {
  final String message;

  const WorkoutDetailsError(this.message);

  @override
  List<Object> get props => [message];
}
