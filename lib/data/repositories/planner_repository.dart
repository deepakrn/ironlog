import 'package:ironlog/data/database_helper.dart';
import 'package:ironlog/data/models/workout_plan.dart';
import 'package:ironlog/data/models/plan_exercise.dart';
import 'package:ironlog/data/models/plan_set.dart';

class PlannerRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insertWorkoutPlan(WorkoutPlan plan) async {
    final db = await dbHelper.database;
    return await db.insert('workout_plans', {
      'date': plan.date.toIso8601String(),
      'notes': plan.notes,
    });
  }

  Future<int> updateWorkoutPlan(WorkoutPlan plan) async {
    final db = await dbHelper.database;
    return await db.update(
      'workout_plans',
      {'date': plan.date.toIso8601String(), 'notes': plan.notes},
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  Future<int> insertPlanExercise(PlanExercise planExercise) async {
    final db = await dbHelper.database;
    return await db.insert('plan_exercises', {
      'planId': planExercise.planId,
      'exerciseId': planExercise.exerciseId,
      'notes': planExercise.notes,
    });
  }

  Future<int> insertPlanSet(PlanSet planSet) async {
    final db = await dbHelper.database;
    return await db.insert('plan_sets', {
      'planExerciseId': planSet.planExerciseId,
      'setNumber': planSet.setNumber,
      'targetReps': planSet.targetReps,
      'targetWeight': planSet.targetWeight,
    });
  }

  Future<List<WorkoutPlan>> getAllWorkoutPlans() async {
    final db = await dbHelper.database;
    final result = await db.query('workout_plans', orderBy: 'date DESC');
    return result.map((json) => WorkoutPlan(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String,
    )).toList();
  }

  Future<List<PlanExercise>> getPlanExercisesForPlan(int planId) async {
    final db = await dbHelper.database;
    final result = await db.query('plan_exercises', where: 'planId = ?', whereArgs: [planId]);
    return result.map((json) => PlanExercise(
      id: json['id'] as int,
      planId: json['planId'] as int,
      exerciseId: json['exerciseId'] as int,
      notes: json['notes'] as String?,
    )).toList();
  }

  Future<List<PlanSet>> getPlanSetsForPlanExercise(int planExerciseId) async {
    final db = await dbHelper.database;
    final result = await db.query('plan_sets', where: 'planExerciseId = ?', whereArgs: [planExerciseId]);
    return result.map((json) => PlanSet(
      id: json['id'] as int,
      planExerciseId: json['planExerciseId'] as int,
      setNumber: json['setNumber'] as int,
      targetReps: json['targetReps'] as String,
      targetWeight: json['targetWeight'] as double,
    )).toList();
  }

  Future<void> deletePlanExercisesAndSets(int planId) async {
    final db = await dbHelper.database;
    final planExercises = await getPlanExercisesForPlan(planId);
    for (var pe in planExercises) {
      await db.delete('plan_sets', where: 'planExerciseId = ?', whereArgs: [pe.id]);
    }
    await db.delete('plan_exercises', where: 'planId = ?', whereArgs: [planId]);
  }

  Future<int> deleteWorkoutPlan(int id) async {
    final db = await dbHelper.database;
    await deletePlanExercisesAndSets(id);
    return await db.delete('workout_plans', where: 'id = ?', whereArgs: [id]);
  }
}