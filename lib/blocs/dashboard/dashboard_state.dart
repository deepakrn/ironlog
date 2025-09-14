import 'package:equatable/equatable.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final int workoutCount;
  final int workoutsLastWeek;
  final int workoutsLastMonth;
  final Map<String, int> tagWorkoutCounts;
  final DateTime startDate;
  final DateTime endDate;

  const DashboardLoaded({
    required this.workoutCount,
    required this.workoutsLastWeek,
    required this.workoutsLastMonth,
    required this.tagWorkoutCounts,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object> get props => [workoutCount, workoutsLastWeek, workoutsLastMonth, tagWorkoutCounts, startDate, endDate];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object> get props => [message];
}