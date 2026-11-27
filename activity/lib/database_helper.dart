import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:product_explorer/product.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db;
    final path = join(
      await getDatabasesPath(), 'product_explorer.db'
    );
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db,version) async {
        await db.execute('''
  CREATE TABLE cached_prodcuts(
  id INTEGER PRIMARY KEY,
  title TEXT,
  description TEXT,
  price REAL,
  category TEXT,
  image TEXT,
  rating REAL))
      }
    )
  }
}

Future<void> cacheProducts(List<Product> products) async {
 final db = await database;
 await db.delete('cached_products');
 final batch = db.batch();
 for (final p in products) {
 batch.insert('cached_products', {
 'id': p.id, 'title': p.title,
 'description': p.description, 'price': p.price,
 'category': p.category, 'image': p.image,
 'rating': p.rating,
 });
 }
 await batch.commit(noResult: true);
}
Future<List<Product>> getCachedProducts() async {
 final db = await database;
 final rows = await db.query('cached_products');
 return rows.map((r) => Product(
 id: r['id'] as int,
 title: r['title'] as String,
 description: r['description'] as String,
 price: r['price'] as double,
 category: r['category'] as String,
 image: r['image'] as String,
 rating: r['rating'] as double,
 )).toList();
}
Future<void> clearCache() async {
 final db = await database;
 await db.delete('cached_products');
}
