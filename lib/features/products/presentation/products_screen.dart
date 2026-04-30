import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/app_shell.dart';
import '../domain/product.dart';
import 'product_form_dialog.dart';
import 'products_controller.dart';

final productSearchProvider = StateProvider<String>((ref) => '');
final productCategoryFilterProvider =
StateProvider<ProductCategory?>((ref) => null);

Future<bool> confirmProductDelete(
    BuildContext context,
    String productName,
    ) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text('Supprimer le produit ?'),
        content: Text(
          'Voulez-vous vraiment supprimer "$productName" ? Cette action est définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      );
    },
  );

  return result ?? false;
}

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsControllerProvider);
    final productsController = ref.read(productsControllerProvider.notifier);
    final search = ref.watch(productSearchProvider);
    final selectedCategory = ref.watch(productCategoryFilterProvider);

    return AppShell(
      subtitle: 'Produits',
      currentIndex: 2,
      child: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Erreur : $error')),
        data: (products) {
          final filteredProducts = products.where((product) {
            final matchSearch = product.name.toLowerCase().contains(
              search.toLowerCase(),
            );

            final matchCategory =
                selectedCategory == null || product.category == selectedCategory;

            return matchSearch && matchCategory;
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Produits',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 56,
                      child: FilledButton.icon(
                        onPressed: () async {
                          final product = await showDialog<Product>(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const ProductFormDialog(),
                          );

                          if (product != null && context.mounted) {
                            await productsController.addProduct(product);

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.name} ajouté avec succès',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.add_circle),
                        label: const Text(
                          'Ajouter un produit',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await productsController.importDefaultProducts();

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Menu importé dans SQLite'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Importer menu'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    SizedBox(
                      width: 360,
                      child: TextField(
                        onChanged: (value) {
                          ref.read(productSearchProvider.notifier).state = value;
                        },
                        decoration: InputDecoration(
                          hintText: 'Rechercher un produit...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                            const BorderSide(color: Color(0xFFEDEDED)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                            const BorderSide(color: Color(0xFFEDEDED)),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    DropdownButton<ProductCategory?>(
                      value: selectedCategory,
                      hint: const Text('Toutes les catégories'),
                      items: const [
                        DropdownMenuItem<ProductCategory?>(
                          value: null,
                          child: Text('Toutes les catégories'),
                        ),
                        DropdownMenuItem(
                          value: ProductCategory.plats,
                          child: Text('Plats'),
                        ),
                        DropdownMenuItem(
                          value: ProductCategory.boissons,
                          child: Text('Boissons'),
                        ),
                        DropdownMenuItem(
                          value: ProductCategory.desserts,
                          child: Text('Desserts'),
                        ),
                        DropdownMenuItem(
                          value: ProductCategory.autres,
                          child: Text('Autres'),
                        ),
                      ],
                      onChanged: (value) {
                        ref.read(productCategoryFilterProvider.notifier).state = value;
                      },
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEDEDED)),
                    ),
                    child: Column(
                      children: [
                        const _ProductsTableHeader(),
                        Expanded(
                          child: filteredProducts.isEmpty
                              ? const Center(
                            child: Text('Aucun produit enregistré'),
                          )
                              : ListView.separated(
                            itemCount: filteredProducts.length,
                            separatorBuilder: (_, __) =>
                            const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];

                              return _ProductRow(
                                product: product,
                                onEdit: () async {
                                  final updatedProduct = await showDialog<Product>(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => ProductFormDialog(product: product),
                                  );

                                  if (updatedProduct != null && context.mounted) {
                                    await productsController.updateProduct(updatedProduct);

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('${updatedProduct.name} modifié avec succès'),
                                        ),
                                      );
                                    }
                                  }
                                },
                                onDelete: () async {
                                  final confirmed = await confirmProductDelete(
                                    context,
                                    product.name,
                                  );

                                  if (!confirmed) return;

                                  await productsController.deleteProduct(product.id);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${product.name} supprimé'),
                                      ),
                                    );
                                  }
                                },
                                onToggleStatus: () async {
                                  await productsController.toggleProductStatus(product.id);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProductsTableHeader extends StatelessWidget {
  const _ProductsTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFAF7),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: const Row(
        children: [
          Expanded(flex: 3, child: Text('Produit')),
          Expanded(flex: 2, child: Text('Catégorie')),
          Expanded(flex: 2, child: Text('Prix')),
          Expanded(flex: 2, child: Text('Statut')),
          SizedBox(width: 140, child: Text('Actions')),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  final Product product;
  final Future<void> Function() onDelete;
  final Future<void> Function() onToggleStatus;
  final Future<void> Function() onEdit;

  const _ProductRow({
    required this.product,
    required this.onDelete,
    required this.onToggleStatus,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final categoryLabel = switch (product.category) {
      ProductCategory.plats => 'Plats',
      ProductCategory.boissons => 'Boissons',
      ProductCategory.desserts => 'Desserts',
      ProductCategory.autres => 'Autres',
    };

    final categoryIcon = switch (product.category) {
      ProductCategory.plats => Icons.restaurant,
      ProductCategory.boissons => Icons.local_drink_outlined,
      ProductCategory.desserts => Icons.icecream_outlined,
      ProductCategory.autres => Icons.more_horiz,
    };

    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: product.imagePath != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(product.imagePath!),
                      width: 64,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  )
                      : const Icon(
                    Icons.fastfood,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    product.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(categoryIcon, color: AppTheme.primary),
                const SizedBox(width: 8),
                Text(categoryLabel),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              formatGnf(product.price),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: ActionChip(
                onPressed: onToggleStatus,
                label: Text(product.isActive ? 'Actif' : 'Désactivé'),
                backgroundColor: product.isActive
                    ? const Color(0xFFEFFAF2)
                    : const Color(0xFFFFEEEE),
                labelStyle: TextStyle(
                  color:
                  product.isActive ? const Color(0xFF168A3A) : Colors.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 140,
            child: Row(
              children: [
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  color: AppTheme.primary,
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}