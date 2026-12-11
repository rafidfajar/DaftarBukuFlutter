import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/buku.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('daftar_buku.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final pathDB = join(dbPath, fileName);

    return await openDatabase(pathDB, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE buku (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        penulis TEXT NOT NULL,
        tahun_terbit INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertBuku(Buku buku) async {
    final db = await instance.database;

    return await db.insert('buku', buku.toMap());
  }

  Future<List<Buku>> getBuku() async {
    final db = await instance.database;

    final result = await db.query('buku', orderBy: 'id DESC');

    return result.map((data) => Buku.fromMap(data)).toList();
  }

  Future<int> updateBuku(Buku buku) async {
    final db = await instance.database;

    return await db.update(
      'buku',
      buku.toMap(),
      where: 'id = ?',
      whereArgs: [buku.id],
    );
  }

  Future<int> deleteBuku(int id) async {
    final db = await instance.database;

    return await db.delete('buku', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
    _database = null;
  }
}
