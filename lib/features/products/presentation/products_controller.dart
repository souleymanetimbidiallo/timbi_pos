import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../data/mock_products.dart';
import '../data/products_local_data_source.dart';
import '../domain/product.dart';

final productsLocalDataSourceProvider = Provider<ProductsLocalDataSource>((ref) {
  return ProductsLocalDataSource(
    database: AppDatabase.instance,
  );
});

final productsControllerProvider =
AsyncNotifierProvider<ProductsController, List<Product>>(
  ProductsController.new,
);

class ProductsController extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    final dataSource = ref.read(productsLocalDataSourceProvider);
    final products = await dataSource.getProducts();

    if (products.isNotEmpty) {
      return products;
    }

    for (final product in mockProducts) {
      await dataSource.insertProduct(product);
    }

    return dataSource.getProducts();
  }

  Future<void> addProduct(Product product) async {
    final dataSource = ref.read(productsLocalDataSourceProvider);

    await dataSource.insertProduct(product);

    final currentProducts = state.value ?? [];
    state = AsyncData([product, ...currentProducts]);
  }

  Future<void> updateProduct(Product product) async {
    final dataSource = ref.read(productsLocalDataSourceProvider);

    await dataSource.updateProduct(product);

    final currentProducts = state.value ?? [];
    state = AsyncData(
      currentProducts.map((item) {
        return item.id == product.id ? product : item;
      }).toList(),
    );
  }

  Future<void> deleteProduct(String productId) async {
    final dataSource = ref.read(productsLocalDataSourceProvider);

    await dataSource.deleteProduct(productId);

    final currentProducts = state.value ?? [];
    state = AsyncData(
      currentProducts.where((product) => product.id != productId).toList(),
    );
  }

  Future<void> toggleProductStatus(String productId) async {
    final currentProducts = state.value ?? [];

    final product = currentProducts.firstWhere(
          (item) => item.id == productId,
    );

    final updatedProduct = Product(
      id: product.id,
      name: product.name,
      price: product.price,
      category: product.category,
      isActive: !product.isActive,
      imagePath: product.imagePath,
    );

    await updateProduct(updatedProduct);
  }

  Future<void> importDefaultProducts() async {
    final dataSource = ref.read(productsLocalDataSourceProvider);

    final currentProducts = state.value ?? [];

    for (final product in mockProducts) {
      final alreadyExists = currentProducts.any((p) => p.id == product.id);

      if (!alreadyExists) {
        await dataSource.insertProduct(product);
      }
    }

    final updatedProducts = await dataSource.getProducts();
    state = AsyncData(updatedProducts);
  }
}