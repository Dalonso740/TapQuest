import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tapquest.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // ---------------------------
  // CREATE TABLES
  // ---------------------------
  Future _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // Leaderboard table
    await db.execute('''
      CREATE TABLE leaderboard (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        score INTEGER NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');
  }

  // ---------------------------
  // USER FUNCTIONS
  // ---------------------------

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    return await db.insert('users', user);
  }

  // Returns user data if valid, null otherwise
  Future<Map<String, dynamic>?> validateLogin(String username, String password) async {
    final db = await instance.database;

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await instance.database;
    return await db.query('users');
  }

  // ---------------------------
  // LEADERBOARD FUNCTIONS
  // ---------------------------

  Future<int> insertScore(int userId, int score) async {
    final db = await instance.database;

    return await db.insert('leaderboard', {
      'userId': userId,
      'score': score,
      'date': DateTime.now().toString().split(" ")[0],
    });
  }

  // Sorted leaderboard with usernames
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT leaderboard.score, leaderboard.date, users.username 
      FROM leaderboard
      JOIN users ON users.id = leaderboard.userId
      ORDER BY leaderboard.score DESC
    ''');
  }

  // ---------------------------
  // CLOSE DATABASE
  // ---------------------------
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}