import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../model/quiz_model.dart';


class QuizDB {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'quiz.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
      CREATE TABLE quiz(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question TEXT,
        optionA TEXT,
        optionB TEXT,
        optionC TEXT,
        optionD TEXT,
        correctAnswer TEXT
      )
      ''');
    });
  }

  Future<void> insertDefaultQuestions() async {
    final db = await database;
    final data = await db.query('quiz');
    if (data.isNotEmpty) return;

    final questions = [
      QuizModel(
        question: 'What is Flutter?',
        optionA: 'SDK',
        optionB: 'Language',
        optionC: 'Database',
        optionD: 'OS',
        correctAnswer: 'SDK',
      ),
      QuizModel(
        question: 'Flutter uses which language?',
        optionA: 'Java',
        optionB: 'Kotlin',
        optionC: 'Dart',
        optionD: 'Swift',
        correctAnswer: 'Dart',
      ),
      QuizModel(
        question: 'StatelessWidget is?',
        optionA: 'Mutable',
        optionB: 'Immutable',
        optionC: 'Dynamic',
        optionD: 'None',
        correctAnswer: 'Immutable',
      ),
      QuizModel(
        question: 'Flutter is developed by?',
        optionA: 'Apple',
        optionB: 'Google',
        optionC: 'Meta',
        optionD: 'Microsoft',
        correctAnswer: 'Google',
      ),
      QuizModel(
        question: 'Layout widget?',
        optionA: 'Text',
        optionB: 'Image',
        optionC: 'Column',
        optionD: 'Icon',
        correctAnswer: 'Column',
      ),
    ];

    for (var q in questions) {
      await db.insert('quiz', q.toMap());
    }
  }

  Future<List<QuizModel>> getQuestions() async {
    final db = await database;
    final result = await db.query('quiz');
    return result.map((e) => QuizModel.fromMap(e)).toList();
  }
}
