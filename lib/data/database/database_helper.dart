import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/product_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('products.db');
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

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        price REAL,
        category TEXT,
        image TEXT,
        rating REAL,
        stock INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY,
        product_id INTEGER NOT NULL UNIQUE,
        title TEXT NOT NULL,
        description TEXT,
        price REAL,
        category TEXT,
        image TEXT,
        rating REAL,
        stock INTEGER,
        added_at TEXT
      )
    ''');
  }

  Future<void> insertProducts(List<Product> products) async {
    final db = await database;
    final batch = db.batch();

    for (var product in products) {
      batch.insert(
        'products',
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final maps = await db.query('products');
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<Product?> getProduct(int id) async {
    final db = await database;
    final results = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? Product.fromMap(results.first) : null;
  }

  Future<void> addFavorite(Product product) async {
    final db = await database;
    final map = product.toMap();
    map['product_id'] = product.id;
    map['added_at'] = DateTime.now().toIso8601String();

    await db.insert(
      'favorites',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(int productId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<bool> isFavorite(int productId) async {
    final db = await database;
    final results = await db.query(
      'favorites',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
    return results.isNotEmpty;
  }

  Future<List<Product>> getFavorites() async {
    final db = await database;
    final maps = await db.query('favorites', orderBy: 'added_at DESC');
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}