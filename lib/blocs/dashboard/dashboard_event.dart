import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object> get props => [];
}

class LoadDashboard extends DashboardEvent {}

class UpdateDateRange extends DashboardEvent {
  final DateTime startDate;
  final DateTime endDate;

  const UpdateDateRange({required this.startDate, required this.endDate});

  @override
  List<Object> get props => [startDate, endDate];
}