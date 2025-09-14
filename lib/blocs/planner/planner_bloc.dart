import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/planner/planner_event.dart';
import 'package:ironlog/blocs/planner/planner_state.dart';
import 'package:ironlog/data/repositories/planner_repository.dart';

class PlannerBloc extends Bloc<PlannerEvent, PlannerState> {
  final PlannerRepository plannerRepository;

  PlannerBloc({required this.plannerRepository}) : super(PlannerInitial()) {
    on<LoadPlans>(_onLoadPlans);
    on<AddPlan>(_onAddPlan);
    on<UpdatePlan>(_onUpdatePlan);
    on<DeletePlan>(_onDeletePlan);
  }

  void _onLoadPlans(LoadPlans event, Emitter<PlannerState> emit) async {
    emit(PlannerLoading());
    try {
      final plans = await plannerRepository.getAllWorkoutPlans();
      emit(PlannerLoaded(plans));
    } catch (e) {
      emit(PlannerError(e.toString()));
    }
  }

  void _onAddPlan(AddPlan event, Emitter<PlannerState> emit) async {
    try {
      final planId = await plannerRepository.insertWorkoutPlan(event.plan);
      for (var exercise in event.exercises) {
        final planExerciseId = await plannerRepository.insertPlanExercise(exercise.copyWith(planId: planId));
        for (var set in event.sets[exercise.exerciseId]!) {
          await plannerRepository.insertPlanSet(set.copyWith(planExerciseId: planExerciseId));
        }
      }
      final plans = await plannerRepository.getAllWorkoutPlans();
      emit(PlannerLoaded(plans));
    } catch (e) {
      emit(PlannerError(e.toString()));
    }
  }

  void _onUpdatePlan(UpdatePlan event, Emitter<PlannerState> emit) async {
    try {
      await plannerRepository.updateWorkoutPlan(event.plan);
      await plannerRepository.deletePlanExercisesAndSets(event.plan.id!);
      for (var exercise in event.exercises) {
        final planExerciseId = await plannerRepository.insertPlanExercise(exercise.copyWith(planId: event.plan.id));
        for (var set in event.sets[exercise.exerciseId]!) {
          await plannerRepository.insertPlanSet(set.copyWith(planExerciseId: planExerciseId));
        }
      }
      final plans = await plannerRepository.getAllWorkoutPlans();
      emit(PlannerLoaded(plans));
    } catch (e) {
      emit(PlannerError(e.toString()));
    }
  }

  void _onDeletePlan(DeletePlan event, Emitter<PlannerState> emit) async {
    try {
      await plannerRepository.deleteWorkoutPlan(event.plan.id!);
      final plans = await plannerRepository.getAllWorkoutPlans();
      emit(PlannerLoaded(plans));
    } catch (e) {
      emit(PlannerError(e.toString()));
    }
  }
}