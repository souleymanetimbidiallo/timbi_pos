enum ProductCategory {
  plats,
  boissons,
  desserts,
  autres,
}

class Product {
  final String id;
  final String name;
  final int price;
  final ProductCategory category;
  final bool isActive;
  final String? imagePath;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.isActive = true,
    this.imagePath,
  });
}