// utils/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/flashcard_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'flashcard_app.db');
    return openDatabase(path, version: 1, onCreate: _createTables);
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE flashcards (
        id TEXT PRIMARY KEY,
        question TEXT NOT NULL,
        answer TEXT NOT NULL,
        category TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Insert default flashcards
    final defaults = [
      {'id': '1', 'question': 'What is Flutter?', 'answer': 'Flutter is Google\'s UI toolkit for building natively compiled applications for mobile, web, and desktop from a single codebase.', 'category': 'Technology', 'createdAt': DateTime.now().toIso8601String()},
      {'id': '2', 'question': 'What is Dart?', 'answer': 'Dart is a client-optimized programming language developed by Google, used primarily for building Flutter apps.', 'category': 'Technology', 'createdAt': DateTime.now().toIso8601String()},
      {'id': '3', 'question': 'What is the capital of Pakistan?', 'answer': 'Islamabad is the capital of Pakistan.', 'category': 'Geography', 'createdAt': DateTime.now().toIso8601String()},
      {'id': '4', 'question': 'What is the speed of light?', 'answer': 'The speed of light is approximately 299,792,458 meters per second (3 × 10⁸ m/s).', 'category': 'Science', 'createdAt': DateTime.now().toIso8601String()},
      {'id': '5', 'question': 'Who wrote Romeo and Juliet?', 'answer': 'Romeo and Juliet was written by William Shakespeare around 1594–1596.', 'category': 'Literature', 'createdAt': DateTime.now().toIso8601String()},
    ];
    for (final card in defaults) {
      await db.insert('flashcards', card);
    }
  }

  Future<int> insertFlashcard(FlashcardModel card) async {
    final db = await database;
    return db.insert('flashcards', card.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateFlashcard(FlashcardModel card) async {
    final db = await database;
    return db.update('flashcards', card.toMap(),
        where: 'id = ?', whereArgs: [card.id]);
  }

  Future<int> deleteFlashcard(String id) async {
    final db = await database;
    return db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<FlashcardModel>> getAllFlashcards() async {
    final db = await database;
    final maps = await db.query('flashcards', orderBy: 'createdAt ASC');
    return maps.map((m) => FlashcardModel.fromMap(m)).toList();
  }

  Future<List<FlashcardModel>> getFlashcardsByCategory(
      String category) async {
    final db = await database;
    final maps = await db.query('flashcards',
        where: 'category = ?', whereArgs: [category]);
    return maps.map((m) => FlashcardModel.fromMap(m)).toList();
  }
}