import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    if (kIsWeb) {
      // On web, we don't have sqflite support by default.
      // We can use a mock database or just skip real database operations.
      // For now, let's return a special mock or handle it in provider.
      // But openDatabase will fail on web.
      throw UnsupportedError('sqflite is not supported on web. Use a web-compatible database.');
    }

    _database = await _initDB('ebook_reader.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onConfigure: _onConfigure,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _addColumnSafe(db, 'books', 'remark', 'TEXT');
    }
    if (oldVersion < 3) {
      await _addColumnSafe(db, 'bookmarks', 'category', 'TEXT');
      await _addColumnSafe(db, 'bookmarks', 'sort_order', 'INTEGER DEFAULT 0');
    }
    if (oldVersion < 4) {
      await _addColumnSafe(db, 'highlights', 'color_index', 'INTEGER DEFAULT 0');
    }
    if (oldVersion < 5) {
      // Final check for all potential missing columns
      await _addColumnSafe(db, 'books', 'remark', 'TEXT');
      await _addColumnSafe(db, 'bookmarks', 'category', 'TEXT');
      await _addColumnSafe(db, 'bookmarks', 'sort_order', 'INTEGER DEFAULT 0');
      await _addColumnSafe(db, 'highlights', 'color_index', 'INTEGER DEFAULT 0');
    }
  }

  Future<void> _addColumnSafe(Database db, String tableName, String columnName, String columnType) async {
    try {
      final columns = await db.rawQuery('PRAGMA table_info($tableName)');
      final columnExists = columns.any((column) => column['name'] == columnName);
      if (!columnExists) {
        await db.execute('ALTER TABLE $tableName ADD COLUMN $columnName $columnType');
      }
    } catch (e) {
      print('Error adding column $columnName to $tableName: $e');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE books (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      author TEXT,
      file_path TEXT UNIQUE NOT NULL,
      file_type TEXT NOT NULL,
      cover_path TEXT,
      total_pages INTEGER,
      total_chapters INTEGER,
      file_size INTEGER,
      added_date INTEGER,
      last_read_date INTEGER,
      remark TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE chapters (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER,
      title TEXT,
      content_offset INTEGER,
      content_length INTEGER,
      page_number INTEGER,
      FOREIGN KEY (book_id) REFERENCES books(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE reading_progress (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER UNIQUE,
      chapter_id INTEGER,
      page_number INTEGER,
      scroll_position REAL,
      last_read_date INTEGER,
      FOREIGN KEY (book_id) REFERENCES books(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE bookmarks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER,
      chapter_id INTEGER,
      page_number INTEGER,
      title TEXT,
      note TEXT,
      created_date INTEGER,
      category TEXT,
      sort_order INTEGER DEFAULT 0,
      FOREIGN KEY (book_id) REFERENCES books(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE highlights (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER,
      chapter_id INTEGER,
      page_number INTEGER,
      start_offset INTEGER,
      end_offset INTEGER,
      text TEXT,
      color TEXT,
      note TEXT,
      created_date INTEGER,
      color_index INTEGER DEFAULT 0,
      FOREIGN KEY (book_id) REFERENCES books(id)
    )
    ''');

    await db.execute('''
    CREATE TABLE app_settings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      key TEXT UNIQUE,
      value TEXT
    )
    ''');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
