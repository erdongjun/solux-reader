import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ebook_reader.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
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
      last_read_date INTEGER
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
