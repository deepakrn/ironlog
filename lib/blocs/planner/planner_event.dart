import 'package:equatable/equatable.dart';
import 'package:ironlog/data/models/plan_exercise.dart';
import 'package:ironlog/data/models/plan_set.dart';
import 'package:ironlog/data/models/workout_plan.dart';

abstract class PlannerEvent extends Equatable {
  const PlannerEvent();

  @override
  List<Object> get props => [];
}

class LoadPlans extends PlannerEvent {}

class AddPlan extends PlannerEvent {
  final WorkoutPlan plan;
  final List<PlanExercise> exercises;
  final Map<int, List<PlanSet>> sets;

  const AddPlan(this.plan, this.exercises, this.sets);

  @override
  List<Object> get props => [plan, exercises, sets];
}

class UpdatePlan extends PlannerEvent {
  final WorkoutPlan plan;
  final List<PlanExercise> exercises;
  final Map<int, List<PlanSet>> sets;

  const UpdatePlan(this.plan, this.exercises, this.sets);

  @override
  List<Object> get props => [plan, exercises, sets];
}

class DeletePlan extends PlannerEvent {
  final WorkoutPlan plan;

  const DeletePlan(this.plan);

  @override
  List<Object> get props => [plan];
}