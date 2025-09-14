import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gorun.db');
    await _fixNullValues();
    await _initializePresetGoals();
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE preset_goals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      workout_type TEXT NOT NULL,
      distance REAL NOT NULL,
      duration REAL NOT NULL,
      calories REAL NOT NULL,
      target_pace_min REAL NOT NULL,
      target_pace_max REAL NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE workout_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      workout_type TEXT NOT NULL,
      distance REAL NOT NULL,
      duration REAL NOT NULL,
      calories REAL NOT NULL,
      target_pace_min REAL NOT NULL,
      target_pace_max REAL NOT NULL,
      timestamp TEXT NOT NULL
    )
    ''');
  }

  Future<void> _initializePresetGoals() async {
    final db = await database;
    final existingGoals = await db.query('preset_goals');
    final workoutTypes = [
      'Outdoor Walking',

      'Outdoor Jogging',
      'Outdoor Running',
      'Outdoor Cycling',
    ];

    for (var workoutType in workoutTypes) {
      if (!existingGoals.any((goal) => goal['workout_type'] == workoutType)) {
        await db.insert('preset_goals', {
          'workout_type': workoutType,
          'distance': 0.0,
          'duration': 0.0,
          'calories': 0.0,
          'target_pace_min': 0.0,
          'target_pace_max': 0.0,
        });
      }
    }
  }

  Future<void> insertPresetGoal(Map<String, dynamic> goal) async {
    final db = await database;
    await db.insert('preset_goals', {
      'workout_type': goal['workout_type'],
      'distance': goal['distance'] ?? 0.0,
      'duration': goal['duration'] ?? 0.0,
      'calories': goal['calories'] ?? 0.0,
      'target_pace_min': goal['target_pace_min'] ?? 0.0,
      'target_pace_max': goal['target_pace_max'] ?? 0.0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getPresetGoals() async {
    final db = await database;
    return await db.query('preset_goals');
  }

  Future<void> updatePresetGoal(Map<String, dynamic> goal) async {
    final db = await database;
    await db.update(
      'preset_goals',
      {
        'distance': goal['distance'] ?? 0.0,
        'duration': goal['duration'] ?? 0.0,
        'calories': goal['calories'] ?? 0.0,
        'target_pace_min': goal['target_pace_min'] ?? 0.0,
        'target_pace_max': goal['target_pace_max'] ?? 0.0,
      },
      where: 'workout_type = ?',
      whereArgs: [goal['workout_type']],
    );
  }

  Future<void> insertWorkoutHistory(Map<String, dynamic> workout) async {
    final db = await database;
    await db.insert('workout_history', {
      'workout_type': workout['workout_type'],
      'distance': workout['distance'] ?? 0.0,
      'duration': workout['duration'] ?? 0.0,
      'calories': workout['calories'] ?? 0.0,
      'target_pace_min': workout['target_pace_min'] ?? 0.0,
      'target_pace_max': workout['target_pace_max'] ?? 0.0,
      'timestamp': workout['timestamp'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> getWorkoutHistory() async {
    final db = await database;
    return await db.query('workout_history');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> _fixNullValues() async {
    final db = await database;
    await db.update('preset_goals', {
      'distance': 0.0,
      'duration': 0.0,
      'calories': 0.0,
      'target_pace_min': 0.0,
      'target_pace_max': 0.0,
    }, where: 'target_pace_min IS NULL OR target_pace_max IS NULL');
  }
}
