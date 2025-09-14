import 'package:equatable/equatable.dart';

class PlanSet extends Equatable {
  final int? id;
  final int planExerciseId;
  final int setNumber;
  final String targetReps;
  final double targetWeight;

  const PlanSet({
    this.id,
    required this.planExerciseId,
    required this.setNumber,
    required this.targetReps,
    required this.targetWeight,
  });

  PlanSet copyWith({
    int? id,
    int? planExerciseId,
    int? setNumber,
    String? targetReps,
    double? targetWeight,
  }) {
    return PlanSet(
      id: id ?? this.id,
      planExerciseId: planExerciseId ?? this.planExerciseId,
      setNumber: setNumber ?? this.setNumber,
      targetReps: targetReps ?? this.targetReps,
      targetWeight: targetWeight ?? this.targetWeight,
    );
  }

  @override
  List<Object?> get props => [id, planExerciseId, setNumber, targetReps, targetWeight];
}
