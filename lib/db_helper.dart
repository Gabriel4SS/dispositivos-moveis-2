import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'contato_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('contatos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE contatos(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL,
      telefone TEXT NOT NULL,
      email TEXT
    )
    ''');
  }

  Future<List<Contato>> getContatos() async {
    final db = await instance.database;
    final result = await db.query('contatos');
    return result.map((json) => Contato.fromMap(json)).toList();
  }

  Future<int> addContato(Contato contato) async {
    final db = await instance.database;
    return await db.insert('contatos', contato.toMap());
  }

  Future<int> updateContato(Contato contato) async {
    final db = await instance.database;
    return await db.update('contatos', contato.toMap(), where: 'id = ?', whereArgs: [contato.id]);
  }

  Future<int> deleteContato(int id) async {
    final db = await instance.database;
    return await db.delete('contatos', where: 'id = ?', whereArgs: [id]);
  }
}
