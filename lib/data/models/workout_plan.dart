import 'package:equatable/equatable.dart';

class WorkoutPlan extends Equatable {
  final int? id;
  final DateTime date;
  final String? notes;

  const WorkoutPlan({
    this.id,
    required this.date,
    this.notes,
  });

  WorkoutPlan copyWith({
    int? id,
    DateTime? date,
    String? notes,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [id, date, notes];
}
