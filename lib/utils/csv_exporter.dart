import 'package:csv/csv.dart';
import 'package:ironlog/data/repositories/exercise_repository.dart';
import 'package:ironlog/data/repositories/workout_repository.dart';

class CsvExporter {
  final ExerciseRepository exerciseRepository;
  final WorkoutRepository workoutRepository;

  CsvExporter({required this.exerciseRepository, required this.workoutRepository});

  Future<String> generateWorkoutsCsv() async {
    final workouts = await workoutRepository.getAllWorkouts();
    final List<List<dynamic>> rows = [];

    rows.add(['Date', 'Workout Notes', 'Exercise', 'Set', 'Weight', 'Reps', 'Rest (s)']);

    for (var workout in workouts) {
      final sets = await workoutRepository.getSetsForWorkout(workout.id!);
      for (var set in sets) {
        final exercise = await exerciseRepository.getExerciseById(set.exerciseId);
        rows.add([
          workout.date.toIso8601String(),
          workout.notes,
          exercise?.name ?? '[Deleted]',
          set.setNumber,
          set.weight,
          set.reps,
          set.restTime,
        ]);
      }
    }

    return const ListToCsvConverter().convert(rows);
  }

  Future<String> generateExercisesCsv() async {
    final exercises = await exerciseRepository.getAll();
    final List<List<dynamic>> rows = [];

    rows.add(['Name', 'Video URL', 'Tags']);

    for (var exercise in exercises) {
      rows.add([
        exercise.name,
        exercise.videoUrl,
        exercise.tags.map((t) => t.name).join(', '),
      ]);
    }

    return const ListToCsvConverter().convert(rows);
  }
}