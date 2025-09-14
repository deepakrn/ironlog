import 'package:equatable/equatable.dart';

class ExerciseSet extends Equatable {
  final int? id;
  final int workoutId;
  final int exerciseId;
  final int setNumber;
  final double weight;
  final int reps;
  final int restTime; // in seconds

  const ExerciseSet({
    this.id,
    required this.workoutId,
    required this.exerciseId,
    required this.setNumber,
    required this.weight,
    required this.reps,
    required this.restTime,
  });

  ExerciseSet copyWith({
    int? id,
    int? workoutId,
    int? exerciseId,
    int? setNumber,
    double? weight,
    int? reps,
    int? restTime,
  }) {
    return ExerciseSet(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      setNumber: setNumber ?? this.setNumber,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      restTime: restTime ?? this.restTime,
    );
  }

  @override
  List<Object?> get props => [id, workoutId, exerciseId, setNumber, weight, reps, restTime];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'workoutId': workoutId,
      'exerciseId': exerciseId,
      'setNumber': setNumber,
      'weight': weight,
      'reps': reps,
      'restTime': restTime,
    };
  }
}
