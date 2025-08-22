import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'produto_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('produtos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE produtos(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT NOT NULL,
      preco REAL NOT NULL,
      descricao TEXT
    )
    ''');
  }

  Future<List<Produto>> getProdutos() async {
    final db = await instance.database;
    final result = await db.query('produtos');
    return result.map((json) => Produto.fromMap(json)).toList();
  }

  Future<int> addProduto(Produto produto) async {
    final db = await instance.database;
    return await db.insert('produtos', produto.toMap());
  }

  Future<int> updateProduto(Produto produto) async {
    final db = await instance.database;
    return await db.update('produtos', produto.toMap(), where: 'id = ?', whereArgs: [produto.id]);
  }

  Future<int> deleteProduto(int id) async {
    final db = await instance.database;
    return await db.delete('produtos', where: 'id = ?', whereArgs: [id]);
  }
}