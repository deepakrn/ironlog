import 'package:equatable/equatable.dart';

class PlanExercise extends Equatable {
  final int? id;
  final int planId;
  final int exerciseId;
  final String? notes;

  const PlanExercise({
    this.id,
    required this.planId,
    required this.exerciseId,
    this.notes,
  });

  PlanExercise copyWith({
    int? id,
    int? planId,
    int? exerciseId,
    String? notes,
  }) {
    return PlanExercise(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      exerciseId: exerciseId ?? this.exerciseId,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [id, planId, exerciseId, notes];
}
