import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'squad_up.db';
  static const int _databaseVersion = 2;

  DatabaseService._internal();

  static final DatabaseService instance = DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE posts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        position_needed TEXT NOT NULL,
        needed_players INTEGER NOT NULL,
        location TEXT NOT NULL,
        event_date TEXT NOT NULL,
        deadline TEXT NOT NULL,
        description TEXT NOT NULL,
        created_by TEXT NOT NULL,
        owner_uid TEXT NOT NULL,
        image_path TEXT,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE applications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        post_id INTEGER NOT NULL,
        full_name TEXT NOT NULL,
        whatsapp TEXT NOT NULL,
        main_position TEXT NOT NULL,
        experience TEXT NOT NULL,
        selfie_path TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (post_id) REFERENCES posts (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    await _seedCategories(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE posts ADD COLUMN owner_uid TEXT NOT NULL DEFAULT ""',
      );
    }
  }

  Future<void> _seedCategories(Database db) async {
    final categories = await db.query('categories');
    if (categories.isNotEmpty) return;

    final seedData = [
      {'name': 'Futsal', 'type': 'sport'},
      {'name': 'Basket', 'type': 'sport'},
      {'name': 'Mobile Legends', 'type': 'esport'},
      {'name': 'Valorant', 'type': 'esport'},
    ];

    for (final category in seedData) {
      await db.insert('categories', category);
    }
  }

  Future<int> insertPost(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('posts', data);
  }

  Future<List<Map<String, dynamic>>> getPosts() async {
    final db = await database;
    return await db.query('posts', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getPostsByOwner(String ownerUid) async {
    final db = await database;
    return await db.query(
      'posts',
      where: 'owner_uid = ?',
      whereArgs: [ownerUid],
      orderBy: 'id DESC',
    );
  }

  Future<int> updatePost(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update(
      'posts',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePost(int id) async {
    final db = await database;

    await db.delete(
      'applications',
      where: 'post_id = ?',
      whereArgs: [id],
    );

    return await db.delete(
      'posts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertApplication(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('applications', data);
  }

  Future<List<Map<String, dynamic>>> getApplications() async {
    final db = await database;
    return await db.query('applications', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getApplicationsByPostId(int postId) async {
    final db = await database;
    return await db.query(
      'applications',
      where: 'post_id = ?',
      whereArgs: [postId],
      orderBy: 'id DESC',
    );
  }
}