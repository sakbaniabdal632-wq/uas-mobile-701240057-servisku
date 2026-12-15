import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/servis.dart';

class DbHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'servisku.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE servis(id INTEGER PRIMARY KEY AUTOINCREMENT, namaKendaraan TEXT, jenisServis TEXT, tanggal TEXT, biaya INTEGER, bengkel TEXT, catatan TEXT)',
        );
      },
    );
  }

  Future<int> insertServis(Servis servis) async {
    final db = await database;
    final map = servis.toMap()..remove('id');
    return await db.insert('servis', map);
  }

  Future<List<Servis>> getAllServis() async {
    final db = await database;
    final maps = await db.query('servis', orderBy: 'tanggal DESC');
    return maps.map((e) => Servis.fromMap(e)).toList();
  }

  Future<int> updateServis(Servis servis) async {
    final db = await database;
    final map = servis.toMap()..remove('id');
    return await db
        .update('servis', map, where: 'id = ?', whereArgs: [servis.id]);
  }

  Future<int> deleteServis(int id) async {
    final db = await database;
    return await db.delete('servis', where: 'id = ?', whereArgs: [id]);
  }
}
