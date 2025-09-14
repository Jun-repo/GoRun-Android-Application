import 'package:go_run/models/reminders.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class ReminderDatabaseHelper {
  static final ReminderDatabaseHelper instance = ReminderDatabaseHelper._init();
  static Database? _database;

  ReminderDatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('reminders.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);
      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
        onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      );
    } catch (e) {
      debugPrint('Error initializing database: $e');
      rethrow;
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        days TEXT NOT NULL,
        repeatWeekly INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertReminder(Reminder reminder) async {
    try {
      final db = await database;
      final map = reminder.toMap()..remove('id');
      return await db.insert('reminders', map);
    } catch (e) {
      debugPrint('Error inserting reminder: $e');
      rethrow;
    }
  }

  Future<List<Reminder>> getReminders() async {
    try {
      final db = await database;
      final maps = await db.query('reminders');
      return maps.map((map) => Reminder.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error getting reminders: $e');
      rethrow;
    }
  }

  Future<Reminder?> getReminderById(int id) async {
    try {
      final db = await database;
      final maps = await db.query(
        'reminders',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (maps.isNotEmpty) return Reminder.fromMap(maps.first);
      return null;
    } catch (e) {
      debugPrint('Error getting reminder by ID: $e');
      rethrow;
    }
  }

  Future<int> updateReminder(Reminder reminder) async {
    try {
      if (reminder.id == null) {
        throw ArgumentError('Cannot update reminder without an ID');
      }
      final db = await database;
      return await db.update(
        'reminders',
        reminder.toMap(),
        where: 'id = ?',
        whereArgs: [reminder.id],
      );
    } catch (e) {
      debugPrint('Error updating reminder: $e');
      rethrow;
    }
  }

  Future<int> deleteReminder(int id) async {
    try {
      final db = await database;
      return await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      debugPrint('Error deleting reminder: $e');
      rethrow;
    }
  }

  Future<void> deleteAllReminders() async {
    try {
      final db = await database;
      await db.delete('reminders');
    } catch (e) {
      debugPrint('Error deleting all reminders: $e');
      rethrow;
    }
  }

  Future close() async {
    try {
      final db = await database;
      db.close();
    } catch (e) {
      debugPrint('Error closing database: $e');
      rethrow;
    }
  }
}
