import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/quran_model.dart';

class DatabaseService {
  static const String tableName = 'memorization';
  static const String favoritesTable = 'favorites';
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'quran_memorization.db');

    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ayahNumber INTEGER NOT NULL,
        surahNumber INTEGER NOT NULL,
        dateMemorized TEXT NOT NULL,
        reviewCount INTEGER DEFAULT 0,
        lastReviewDate TEXT NOT NULL,
        confidence REAL DEFAULT 0.0,
        UNIQUE(ayahNumber, surahNumber)
      )
    ''');

    await db.execute('''
      CREATE TABLE $favoritesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ayahNumber INTEGER NOT NULL,
        surahNumber INTEGER NOT NULL,
        dateSaved TEXT NOT NULL,
        UNIQUE(ayahNumber, surahNumber)
      )
    ''');
  }

  /// Add a memorized verse
  Future<int> addMemorized(MemorizationRecord record) async {
    final db = await database;
    return db.insert(
      tableName,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update memorized verse (for confidence and review tracking)
  Future<int> updateMemorized(MemorizationRecord record) async {
    final db = await database;
    return db.update(
      tableName,
      record.toMap(),
      where: 'surahNumber = ? AND ayahNumber = ?',
      whereArgs: [record.surahNumber, record.ayahNumber],
    );
  }

  /// Remove a memorized verse
  Future<int> removeMemorized(int surahNumber, int ayahNumber) async {
    final db = await database;
    return db.delete(
      tableName,
      where: 'surahNumber = ? AND ayahNumber = ?',
      whereArgs: [surahNumber, ayahNumber],
    );
  }

  /// Get all memorized verses
  Future<List<MemorizationRecord>> getAllMemorized() async {
    final db = await database;
    final maps = await db.query(tableName);
    return List.generate(maps.length, (i) {
      return MemorizationRecord.fromMap(maps[i]);
    });
  }

  /// Get memorized verses for a specific Surah
  Future<List<MemorizationRecord>> getMemorizedBySurah(int surahNumber) async {
    final db = await database;
    final maps = await db.query(
      tableName,
      where: 'surahNumber = ?',
      whereArgs: [surahNumber],
    );
    return List.generate(maps.length, (i) {
      return MemorizationRecord.fromMap(maps[i]);
    });
  }

  /// Check if a verse is memorized
  Future<bool> isMemorized(int surahNumber, int ayahNumber) async {
    final db = await database;
    final maps = await db.query(
      tableName,
      where: 'surahNumber = ? AND ayahNumber = ?',
      whereArgs: [surahNumber, ayahNumber],
    );
    return maps.isNotEmpty;
  }

  /// Add a favorite verse
  Future<int> addFavorite(int surahNumber, int ayahNumber) async {
    final db = await database;
    return db.insert(favoritesTable, {
      'ayahNumber': ayahNumber,
      'surahNumber': surahNumber,
      'dateSaved': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  /// Remove a favorite verse
  Future<int> removeFavorite(int surahNumber, int ayahNumber) async {
    final db = await database;
    return db.delete(
      favoritesTable,
      where: 'surahNumber = ? AND ayahNumber = ?',
      whereArgs: [surahNumber, ayahNumber],
    );
  }

  /// Get all favorite verses
  Future<List<Map<String, dynamic>>> getAllFavorites() async {
    final db = await database;
    return db.query(favoritesTable);
  }

  /// Check if a verse is favorite
  Future<bool> isFavorite(int surahNumber, int ayahNumber) async {
    final db = await database;
    final maps = await db.query(
      favoritesTable,
      where: 'surahNumber = ? AND ayahNumber = ?',
      whereArgs: [surahNumber, ayahNumber],
    );
    return maps.isNotEmpty;
  }

  /// Get total memorized count
  Future<int> getTotalMemorized() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableName',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Delete all data
  Future<void> deleteAll() async {
    final db = await database;
    await db.delete(tableName);
    await db.delete(favoritesTable);
  }
}
