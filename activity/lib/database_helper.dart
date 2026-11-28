import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'product.dart';

class DatabaseHelper {
  static Future<Database>? _database;
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    try {
      return await openDatabase(
        join(await getDatabasesPath(), 'product_explorer.db'),
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE cached_products(
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            price REAL NOT NULL,
            category TEXT NOT NULL,
            image TEXT NOT NULL,
            rating REAL NOT NULL
          )
        '''),
      );
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<void> cacheProducts(List<Product> products) async {
    final db = await database;
    // Replace atomically: failed inserts must not erase the previous cache.
    await db.transaction((txn) async {
      await txn.delete('cached_products');
      final batch = txn.batch();
      for (final product in products) {
        batch.insert('cached_products', product.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Product>> getCachedProducts() async {
    final db = await database;
    final rows = await db.query('cached_products', orderBy: 'id');
    return rows.map(Product.fromMap).toList();
  }

  Future<void> clearCache() async {
    final db = await database;
    await db.delete('cached_products');
  }
}
