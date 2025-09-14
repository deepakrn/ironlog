import 'package:ironlog/data/database_helper.dart';
import 'package:ironlog/data/models/exercise.dart';
import 'package:ironlog/data/models/tag.dart';

class ExerciseRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insert(Exercise exercise) async {
    final db = await dbHelper.database;
    final exerciseId = await db.insert('exercises', {
      'name': exercise.name,
      'videoUrl': exercise.videoUrl,
      'is_preloaded': 0, // User-added exercises are not preloaded
    });

    for (final tag in exercise.tags) {
      await db.insert('exercise_tags', {
        'exerciseId': exerciseId,
        'tagId': tag.id,
      });
    }

    return exerciseId;
  }

  Future<List<Exercise>> getAll() async {
    final db = await dbHelper.database;
    final result = await db.query('exercises');
    final exercises = <Exercise>[];

    for (final json in result) {
      final exercise = Exercise(
        id: json['id'] as int,
        name: json['name'] as String,
        videoUrl: json['videoUrl'] as String?,
        isPreloaded: json['is_preloaded'] == 1,
        tags: await _getTagsForExercise(json['id'] as int),
      );
      exercises.add(exercise);
    }

    return exercises;
  }

  Future<List<Tag>> _getTagsForExercise(int exerciseId) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT t.id, t.name
      FROM tags t
      INNER JOIN exercise_tags et ON t.id = et.tagId
      WHERE et.exerciseId = ?
    ''', [exerciseId]);

    return result.map((json) => Tag(
      id: json['id'] as int,
      name: json['name'] as String,
    )).toList();
  }

  Future<int> delete(int id) async {
    final db = await dbHelper.database;
    return await db.delete('exercises', where: 'id = ?', whereArgs: [id]);
  }

  Future<Exercise?> getExerciseById(int id) async {
    final db = await dbHelper.database;
    final result = await db.query('exercises', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      final json = result.first;
      return Exercise(
        id: json['id'] as int,
        name: json['name'] as String,
        videoUrl: json['videoUrl'] as String?,
        isPreloaded: json['is_preloaded'] == 1,
        tags: await _getTagsForExercise(json['id'] as int),
      );
    }
    return null;
  }

  Future<int> update(Exercise exercise) async {
    final db = await dbHelper.database;
    await db.delete('exercise_tags', where: 'exerciseId = ?', whereArgs: [exercise.id]);
    for (var tag in exercise.tags) {
      await db.insert('exercise_tags', {'exerciseId': exercise.id, 'tagId': tag.id});
    }
    return await db.update(
      'exercises',
      {'name': exercise.name, 'videoUrl': exercise.videoUrl},
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  Future<List<Exercise>> getExercisesByTag(int tagId) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery('''
      SELECT e.*
      FROM exercises e
      JOIN exercise_tags et ON e.id = et.exerciseId
      WHERE et.tagId = ?
    ''', [tagId]);
    
    final exercises = <Exercise>[];
    for (final json in result) {
      exercises.add(Exercise.fromMap(json).copyWith(
        tags: await _getTagsForExercise(json['id'] as int),
      ));
    }
    return exercises;
  }
}
