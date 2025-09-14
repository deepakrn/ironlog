import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/workout_plan.dart';

abstract class PlannerState extends Equatable {
  const PlannerState();

  @override
  List<Object> get props => [];
}

class PlannerInitial extends PlannerState {}

class PlannerLoading extends PlannerState {}

class PlannerLoaded extends PlannerState {
  final List<WorkoutPlan> plans;

  const PlannerLoaded(this.plans);

  @override
  List<Object> get props => [plans];
}

class PlannerError extends PlannerState {
  final String message;

  const PlannerError(this.message);

  @override
  List<Object> get props => [message];
}
