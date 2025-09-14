import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ironlog.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    // Bumping version to 8 to add the is_preloaded column
    return await openDatabase(path, version: 8, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    await _createAllTables(db);
    await _seedDatabase(db);
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 8) {
      // Drop and recreate for a clean slate, as the previous version was also a clean slate.
      await db.execute('DROP TABLE IF EXISTS exercises');
      await db.execute('DROP TABLE IF EXISTS tags');
      await db.execute('DROP TABLE IF EXISTS exercise_tags');
      await db.execute('DROP TABLE IF EXISTS workout_plans');
      await db.execute('DROP TABLE IF EXISTS plan_exercises');
      await db.execute('DROP TABLE IF EXISTS plan_sets');
      
      await _createAllTables(db);
      await _seedDatabase(db);
    }
  }

  Future _createAllTables(Database db) async {
    await db.execute('''
      CREATE TABLE exercises(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        videoUrl TEXT,
        is_preloaded INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE tags(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise_tags(
        exerciseId INTEGER,
        tagId INTEGER,
        FOREIGN KEY (exerciseId) REFERENCES exercises (id) ON DELETE CASCADE,
        FOREIGN KEY (tagId) REFERENCES tags (id) ON DELETE CASCADE,
        PRIMARY KEY (exerciseId, tagId)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS workouts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS sets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workoutId INTEGER,
        exerciseId INTEGER,
        setNumber INTEGER,
        weight REAL,
        reps INTEGER,
        restTime INTEGER,
        FOREIGN KEY (workoutId) REFERENCES workouts (id) ON DELETE CASCADE,
        FOREIGN KEY (exerciseId) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');
    await _createPlanTables(db);
  }

  Future _createPlanTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS workout_plans(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS plan_exercises(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        planId INTEGER,
        exerciseId INTEGER,
        notes TEXT,
        FOREIGN KEY (planId) REFERENCES workout_plans (id) ON DELETE CASCADE,
        FOREIGN KEY (exerciseId) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS plan_sets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        planExerciseId INTEGER,
        setNumber INTEGER,
        targetReps TEXT,
        targetWeight REAL,
        FOREIGN KEY (planExerciseId) REFERENCES plan_exercises (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seedDatabase(Database db) async {
    final tags = {
      'Chest': ['Barbell Bench Press', 'Push-up', 'Dumbbell Flyes', 'Incline Dumbbell Press'],
      'Back': ['Pull-up', 'Deadlift', 'Bent-over Row', 'Lat Pulldown'],
      'Shoulders': ['Overhead Press', 'Lateral Raise', 'Face Pull', 'Arnold Press'],
      'Biceps': ['Bicep Curl', 'Hammer Curl', 'Chin-up'],
      'Triceps': ['Tricep Dips', 'Skull Crusher', 'Tricep Pushdown'],
      'Quads': ['Squat', 'Lunge', 'Leg Press', 'Goblet Squat'],
      'Hamstrings': ['Romanian Deadlift', 'Leg Curl', 'Kettlebell Swing'],
      'Glutes': ['Hip Thrust', 'Bulgarian Split Squat', 'Sumo Deadlift'],
      'Calves': ['Calf Raise'],
      'Core': ['Plank', 'Leg Raise', 'Russian Twist'],
      'Full Body': ['Thruster', 'Clean and Jerk', 'Snatch', 'Burpee'],
      'Cardio': ['Jumping Jacks', 'Mountain Climbers'],
      'Plyometrics': ['Box Jump', 'Jump Squat'],
    };

    final exercises = {
      'Barbell Bench Press': 'https://www.youtube.com/watch?v=rT7DgCr-3pg',
      'Push-up': 'https://www.youtube.com/watch?v=IODxDxX7oi4',
      'Dumbbell Flyes': 'https://www.youtube.com/watch?v=eozdVDA78K0',
      'Incline Dumbbell Press': 'https://www.youtube.com/watch?v=8iPEnn-ltC8',
      'Pull-up': 'https://www.youtube.com/watch?v=eGo4IYlbE5g',
      'Deadlift': 'https://www.youtube.com/watch?v=ytGaGIn3SjE',
      'Bent-over Row': 'https://www.youtube.com/watch?v=vT2GjY_Umpw',
      'Lat Pulldown': 'https://www.youtube.com/watch?v=0oe_w4_v4aI',
      'Overhead Press': 'https://www.youtube.com/watch?v=2yjwXTZQDDI',
      'Lateral Raise': 'https://www.youtube.com/watch?v=3VcKaXpzqRo',
      'Face Pull': 'https://www.youtube.com/watch?v=eIq5CB9wYoA',
      'Arnold Press': 'https://www.youtube.com/watch?v=6Z15_WdXmVw',
      'Bicep Curl': 'https://www.youtube.com/watch?v=sAq_ocpRh_I',
      'Hammer Curl': 'https://www.youtube.com/watch?v=zC3nLlEvin4',
      'Chin-up': 'https://www.youtube.com/watch?v=b-ztHjPYh_4',
      'Tricep Dips': 'https://www.youtube.com/watch?v=6kALsW_J8MA',
      'Skull Crusher': 'https://www.youtube.com/watch?v=d_KZxkY_0cM',
      'Tricep Pushdown': 'https://www.youtube.com/watch?v=2-LAMcpzODU',
      'Squat': 'https://www.youtube.com/watch?v=bEv6CCg2BC8',
      'Lunge': 'https://www.youtube.com/watch?v=QO_oBT4v_pA',
      'Leg Press': 'https://www.youtube.com/watch?v=IZxyjW7MPJQ',
      'Goblet Squat': 'https://www.youtube.com/watch?v=meXo-d93pMk',
      'Romanian Deadlift': 'https://www.youtube.com/watch?v=2_A-yM5-3_4',
      'Leg Curl': 'https://www.youtube.com/watch?v=1Tq3QdYUuHs',
      'Kettlebell Swing': 'https://www.youtube.com/watch?v=YSxHifyI6s8',
      'Hip Thrust': 'https://www.youtube.com/watch?v=xDmFkJxPzeM',
      'Bulgarian Split Squat': 'https://www.youtube.com/watch?v=2C-uNgKwPLE',
      'Sumo Deadlift': 'https://www.youtube.com/watch?v=XsrD5y8EIKU',
      'Calf Raise': 'https://www.youtube.com/watch?v=3u7EAtX7Y8I',
      'Plank': 'https://www.youtube.com/watch?v=pSHjTRCQxIw',
      'Leg Raise': 'https://www.youtube.com/watch?v=l4kQd9eWclE',
      'Russian Twist': 'https://www.youtube.com/watch?v=wkD8rjkodUI',
      'Thruster': 'https://www.youtube.com/watch?v=M2dC6-Q7pcc',
      'Clean and Jerk': 'https://www.youtube.com/watch?v=8_G0-y_qg-o',
      'Snatch': 'https://www.youtube.com/watch?v=9xQp2sldyts',
      'Burpee': 'https://www.youtube.com/watch?v=auBLPXO8Fww',
      'Jumping Jacks': 'https://www.youtube.com/watch?v=c4DAnQ6DtF8',
      'Mountain Climbers': 'https://www.youtube.com/watch?v=w2iT_Q4-6vo',
      'Box Jump': 'https://www.youtube.com/watch?v=52r_Ul5k03g',
      'Jump Squat': 'https://www.youtube.com/watch?v=U4s4m72D7Gg',
    };

    final tagIds = <String, int>{};
    for (var tagName in tags.keys) {
      final tagId = await db.insert('tags', {'name': tagName});
      tagIds[tagName] = tagId;
    }

    for (var exerciseName in exercises.keys) {
      final exerciseId = await db.insert('exercises', {
        'name': exerciseName,
        'videoUrl': exercises[exerciseName],
        'is_preloaded': 1,
      });
      for (var tagName in tags.keys) {
        if (tags[tagName]!.contains(exerciseName)) {
          await db.insert('exercise_tags', {'exerciseId': exerciseId, 'tagId': tagIds[tagName]});
        }
      }
    }
  }
}