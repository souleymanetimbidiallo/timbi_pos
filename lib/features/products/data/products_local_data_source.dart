import '../../../core/database/app_database.dart';
import '../domain/product.dart';

class ProductsLocalDataSource {
  final AppDatabase database;

  ProductsLocalDataSource({
    required this.database,
  });

  Future<List<Product>> getProducts() async {
    final db = await database.database;

    final rows = await db.query(
      'products',
      orderBy: 'name ASC',
    );

    return rows.map((row) {
      return Product(
        id: row['id'] as String,
        name: row['name'] as String,
        price: row['price'] as int,
        category: _categoryFromString(row['category'] as String),
        isActive: (row['is_active'] as int) == 1,
        imagePath: row['image_path'] as String?,
      );
    }).toList();
  }

  Future<void> insertProduct(Product product) async {
    final db = await database.database;

    await db.insert(
      'products',
      _toMap(product),
    );
  }

  Future<void> updateProduct(Product product) async {
    final db = await database.database;

    await db.update(
      'products',
      _toMap(product),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String productId) async {
    final db = await database.database;

    await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Map<String, Object?> _toMap(Product product) {
    return {
      'id': product.id,
      'name': product.name,
      'price': product.price,
      'category': product.category.name,
      'is_active': product.isActive ? 1 : 0,
      'image_path': product.imagePath,
    };
  }

  ProductCategory _categoryFromString(String value) {
    return ProductCategory.values.firstWhere(
          (category) => category.name == value,
      orElse: () => ProductCategory.autres,
    );
  }
}