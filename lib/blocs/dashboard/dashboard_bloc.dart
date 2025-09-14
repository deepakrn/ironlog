import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ironlog/blocs/dashboard/dashboard_event.dart';
import 'package:ironlog/blocs/dashboard/dashboard_state.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final WorkoutRepository workoutRepository;
  final ExerciseRepository exerciseRepository;

  DashboardBloc({required this.workoutRepository, required this.exerciseRepository}) : super(DashboardInitial()) {
    on<LoadDashboard>(_onLoadDashboard);
    on<UpdateDateRange>(_onUpdateDateRange);
  }

  void _onLoadDashboard(LoadDashboard event, Emitter<DashboardState> emit) async {
    emit(DashboardLoading());
    try {
      final workoutCount = await workoutRepository.getAllWorkouts().then((workouts) => workouts.length);
      final workoutsLastWeek = await workoutRepository.getWorkoutCountLastDays(7);
      final workoutsLastMonth = await workoutRepository.getWorkoutCountLastDays(30);
      final endDate = DateTime.now();
      final startDate = endDate.subtract(const Duration(days: 30));
      final tagWorkoutCounts = await workoutRepository.getWorkoutCountsByTag(startDate: startDate, endDate: endDate);

      emit(DashboardLoaded(
        workoutCount: workoutCount,
        workoutsLastWeek: workoutsLastWeek,
        workoutsLastMonth: workoutsLastMonth,
        tagWorkoutCounts: tagWorkoutCounts,
        startDate: startDate,
        endDate: endDate,
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }

  void _onUpdateDateRange(UpdateDateRange event, Emitter<DashboardState> emit) async {
    if (state is DashboardLoaded) {
      final currentState = state as DashboardLoaded;
      emit(DashboardLoading());
      try {
        final tagWorkoutCounts = await workoutRepository.getWorkoutCountsByTag(startDate: event.startDate, endDate: event.endDate);
        emit(currentState.copyWith(
          tagWorkoutCounts: tagWorkoutCounts,
          startDate: event.startDate,
          endDate: event.endDate,
        ));
      } catch (e) {
        emit(DashboardError(e.toString()));
      }
    }
  }
}

extension DashboardLoadedCopy on DashboardLoaded {
  DashboardLoaded copyWith({
    int? workoutCount,
    int? workoutsLastWeek,
    int? workoutsLastMonth,
    Map<String, int>? tagWorkoutCounts,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return DashboardLoaded(
      workoutCount: workoutCount ?? this.workoutCount,
      workoutsLastWeek: workoutsLastWeek ?? this.workoutsLastWeek,
      workoutsLastMonth: workoutsLastMonth ?? this.workoutsLastMonth,
      tagWorkoutCounts: tagWorkoutCounts ?? this.tagWorkoutCounts,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}