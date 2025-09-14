import 'package:equatable/equatable.dart';

class Workout extends Equatable {
  final int? id;
  final DateTime date;
  final String? notes;

  const Workout({
    this.id,
    required this.date,
    this.notes,
  });

  Workout copyWith({
    int? id,
    DateTime? date,
    String? notes,
  }) {
    return Workout(
      id: id ?? this.id,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [id, date, notes];
}