import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/workout/workout_event.dart';
import 'package:ironlog/blocs/workout/workout_state.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';

class WorkoutBloc extends Bloc<WorkoutEvent, WorkoutState> {
  final WorkoutRepository workoutRepository;

  WorkoutBloc({required this.workoutRepository}) : super(WorkoutInitial()) {
    on<LoadWorkouts>(_onLoadWorkouts);
    on<AddWorkout>(_onAddWorkout);
    on<UpdateWorkout>(_onUpdateWorkout);
    on<DeleteWorkout>(_onDeleteWorkout);
  }

  void _onLoadWorkouts(LoadWorkouts event, Emitter<WorkoutState> emit) async {
    emit(WorkoutLoading());
    try {
      final workouts = await workoutRepository.getAllWorkouts();
      emit(WorkoutLoaded(workouts));
    } catch (e) {
      emit(WorkoutError(e.toString()));
    }
  }

  void _onAddWorkout(AddWorkout event, Emitter<WorkoutState> emit) async {
    try {
      final workoutId = await workoutRepository.insertWorkout(event.workout);
      for (var set in event.sets) {
        final setWithId = set.copyWith(workoutId: workoutId);
        await workoutRepository.insertSet(setWithId);
      }
      final workouts = await workoutRepository.getAllWorkouts();
      emit(WorkoutLoaded(workouts));
    } catch (e) {
      emit(WorkoutError(e.toString()));
    }
  }

  void _onUpdateWorkout(UpdateWorkout event, Emitter<WorkoutState> emit) async {
    try {
      await workoutRepository.updateWorkout(event.workout, event.sets);
      final workouts = await workoutRepository.getAllWorkouts();
      emit(WorkoutLoaded(workouts));
    } catch (e) {
      emit(WorkoutError(e.toString()));
    }
  }

  void _onDeleteWorkout(DeleteWorkout event, Emitter<WorkoutState> emit) async {
    try {
      await workoutRepository.delete(event.workout.id!);
      final workouts = await workoutRepository.getAllWorkouts();
      emit(WorkoutLoaded(workouts));
    } catch (e) {
      emit(WorkoutError(e.toString()));
    }
  }
}