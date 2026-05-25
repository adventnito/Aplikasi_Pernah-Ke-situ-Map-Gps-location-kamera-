import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/wisata.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pernah_ke_situ.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE wisata (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        rating REAL NOT NULL DEFAULT 0,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        tanggalKunjungan TEXT NOT NULL,
        fotoPath TEXT
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE wisata ADD COLUMN fotoPath TEXT');
    }
  }

  Future<int> insertWisata(Wisata wisata) async {
    final db = await database;
    return db.insert('wisata', wisata.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Wisata>> getAllWisata() async {
    final db = await database;
    final maps = await db.query('wisata', orderBy: 'id DESC');
    return maps.map((m) => Wisata.fromMap(m)).toList();
  }

  Future<Wisata?> getWisataById(int id) async {
    final db = await database;
    final maps = await db.query('wisata', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Wisata.fromMap(maps.first);
    return null;
  }

  Future<int> updateWisata(Wisata wisata) async {
    final db = await database;
    return db.update('wisata', wisata.toMap(),
        where: 'id = ?', whereArgs: [wisata.id]);
  }

  Future<int> deleteWisata(int id) async {
    final db = await database;
    return db.delete('wisata', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}