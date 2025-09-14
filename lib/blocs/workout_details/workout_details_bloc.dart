import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout_details/workout_details_event.dart';
import 'package:ironlog/blocs/workout_details/workout_details_state.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';

class WorkoutDetailsBloc extends Bloc<WorkoutDetailsEvent, WorkoutDetailsState> {
  final WorkoutRepository workoutRepository;
  final ExerciseRepository exerciseRepository;

  WorkoutDetailsBloc({required this.workoutRepository, required this.exerciseRepository}) : super(WorkoutDetailsInitial()) {
    on<LoadWorkoutDetails>(_onLoadWorkoutDetails);
    on<UpdateSet>(_onUpdateSet);
    on<DeleteSet>(_onDeleteSet);
  }

  void _onLoadWorkoutDetails(LoadWorkoutDetails event, Emitter<WorkoutDetailsState> emit) async {
    emit(WorkoutDetailsLoading());
    try {
      final sets = await workoutRepository.getSetsForWorkout(event.workoutId);
      final exercises = <int, Exercise>{};
      for (var set in sets) {
        if (!exercises.containsKey(set.exerciseId)) {
          final exercise = await exerciseRepository.getExerciseById(set.exerciseId);
          if (exercise != null) {
            exercises[set.exerciseId] = exercise;
          }
        }
      }
      emit(WorkoutDetailsLoaded(sets, exercises));
    } catch (e) {
      emit(WorkoutDetailsError(e.toString()));
    }
  }

  void _onUpdateSet(UpdateSet event, Emitter<WorkoutDetailsState> emit) async {
    try {
      await workoutRepository.updateSet(event.set);
      add(LoadWorkoutDetails(event.set.workoutId));
    } catch (e) {
      emit(WorkoutDetailsError(e.toString()));
    }
  }

  void _onDeleteSet(DeleteSet event, Emitter<WorkoutDetailsState> emit) async {
    try {
      await workoutRepository.deleteSet(event.set.id!);
      add(LoadWorkoutDetails(event.set.workoutId));
    } catch (e) {
      emit(WorkoutDetailsError(e.toString()));
    }
  }
}
