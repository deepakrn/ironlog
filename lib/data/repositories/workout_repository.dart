import 'package:ironlog/data/database_helper.dart';
import 'package:ironlog/data/models/workout.dart';
import 'package:ironlog/data/models/set.dart';
import 'package:sqflite/sqflite.dart';

class WorkoutRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insertWorkout(Workout workout) async {
    final db = await dbHelper.database;
    return await db.insert('workouts', {
      'date': workout.date.toIso8601String(),
      'notes': workout.notes,
    });
  }

  Future<int> insertSet(ExerciseSet set) async {
    final db = await dbHelper.database;
    return await db.insert('sets', {
      'workoutId': set.workoutId,
      'exerciseId': set.exerciseId,
      'setNumber': set.setNumber,
      'weight': set.weight,
      'reps': set.reps,
      'restTime': set.restTime,
    });
  }

  Future<List<Workout>> getAllWorkouts() async {
    final db = await dbHelper.database;
    final result = await db.query('workouts', orderBy: 'date DESC');
    return result.map((json) => Workout(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
    )).toList();
  }

  Future<List<ExerciseSet>> getSetsForWorkout(int workoutId) async {
    final db = await dbHelper.database;
    final result = await db.query('sets', where: 'workoutId = ?', whereArgs: [workoutId]);
    return result.map((json) => ExerciseSet(
      id: json['id'] as int,
      workoutId: json['workoutId'] as int,
      exerciseId: json['exerciseId'] as int,
      setNumber: json['setNumber'] as int,
      weight: json['weight'] as double,
      reps: json['reps'] as int,
      restTime: json['restTime'] as int,
    )).toList();
  }

  Future<int> delete(int id) async {
    final db = await dbHelper.database;
    await db.delete('sets', where: 'workoutId = ?', whereArgs: [id]);
    return await db.delete('workouts', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateWorkout(Workout workout, List<ExerciseSet> sets) async {
    final db = await dbHelper.database;
    await db.update(
      'workouts',
      {'date': workout.date.toIso8601String(), 'notes': workout.notes},
      where: 'id = ?',
      whereArgs: [workout.id],
    );

    // Easiest way to handle set changes is to delete all and re-insert
    await db.delete('sets', where: 'workoutId = ?', whereArgs: [workout.id]);
    for (var set in sets) {
      await insertSet(set.copyWith(workoutId: workout.id));
    }
    return workout.id!;
  }

  Future<Map<String, int>> getWorkoutCountsByTag({DateTime? startDate, DateTime? endDate}) async {
    final db = await dbHelper.database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (startDate != null && endDate != null) {
      whereClause = 'WHERE w.date BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    }

    final result = await db.rawQuery('''
      SELECT t.name, COUNT(DISTINCT w.id) as count
      FROM tags t
      JOIN exercise_tags et ON t.id = et.tagId
      JOIN exercises e ON et.exerciseId = e.id
      JOIN sets s ON e.id = s.exerciseId
      JOIN workouts w ON s.workoutId = w.id
      $whereClause
      GROUP BY t.name
    ''', whereArgs);
    return { for (var row in result) row['name'] as String: row['count'] as int };
  }

  Future<int> getWorkoutCountLastDays(int days) async {
    final db = await dbHelper.database;
    final date = DateTime.now().subtract(Duration(days: days));
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM workouts WHERE date >= ?',
      [date.toIso8601String()],
    );
    final count = Sqflite.firstIntValue(result);
    return count ?? 0;
  }

  Future<int> updateSet(ExerciseSet set) async {
    final db = await dbHelper.database;
    return await db.update('sets', set.toMap(), where: 'id = ?', whereArgs: [set.id]);
  }

  Future<int> deleteSet(int id) async {
    final db = await dbHelper.database;
    return await db.delete('sets', where: 'id = ?', whereArgs: [id]);
  }
}
