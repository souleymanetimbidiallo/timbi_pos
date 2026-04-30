import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/app_shell.dart';
import '../../cart/presentation/cart_controller.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/products_controller.dart';
import '../../sales/domain/sale.dart';
import '../../sales/presentation/payment_dialog.dart';
import '../../sales/presentation/sales_controller.dart';

final selectedPosCategoryProvider =
StateProvider<ProductCategory>((ref) => ProductCategory.plats);

class PosScreen extends ConsumerWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartControllerProvider);
    final cart = ref.read(cartControllerProvider.notifier);
    final productsAsync = ref.watch(productsControllerProvider);
    final selectedCategory = ref.watch(selectedPosCategoryProvider);

    return AppShell(
      subtitle: 'Caisse',
      currentIndex: 0,
      child: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Erreur : $error')),
        data: (products) {
          final activeProducts = products
              .where((p) => p.isActive && p.category == selectedCategory)
              .toList();

          return Row(
            children: [
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _CategoryTabs(
                        selectedCategory: selectedCategory,
                        onCategorySelected: (category) {
                          ref.read(selectedPosCategoryProvider.notifier).state = category;
                        },
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: activeProducts.isEmpty
                            ? const Center(
                          child: Text(
                            'Aucun produit dans cette catégorie',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontSize: 16,
                            ),
                          ),
                        )
                            : GridView.builder(
                          itemCount: activeProducts.length,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 18,
                            childAspectRatio: 1.05,
                          ),
                          itemBuilder: (context, index) {
                            final product = activeProducts[index];

                            return _ProductCard(
                              product: product,
                              onTap: () => cart.addProduct(product),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 430,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    left: BorderSide(color: Color(0xFFEDEDED)),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shopping_cart,
                            color: AppTheme.primary,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Panier (${cartItems.length})',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed:
                            cartItems.isEmpty ? null : () => cart.clearCart(),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Vider'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: cartItems.isEmpty
                          ? const Center(
                        child: Text(
                          'Aucun produit sélectionné',
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 16,
                          ),
                        ),
                      )
                          : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: cartItems.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final item = cartItems[index];

                          return _CartItemTile(
                            itemName: item.product.name,
                            unitPrice: item.product.price,
                            quantity: item.quantity,
                            total: item.total,
                            onDecrease: () =>
                                cart.decreaseProduct(item.product.id),
                            onIncrease: () => cart.addProduct(item.product),
                            onDelete: () =>
                                cart.removeProduct(item.product.id),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Color(0xFFEDEDED)),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                formatGnf(cart.total),
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 64,
                            child: FilledButton.icon(
                              onPressed: cartItems.isEmpty
                                  ? null
                                  : () async {
                                final result =
                                await showDialog<SalePaymentMethod>(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) =>
                                      PaymentDialog(total: cart.total),
                                );

                                if (result != null) {
                                  await ref
                                      .read(
                                    salesControllerProvider.notifier,
                                  )
                                      .createSale(
                                    cartItems: cartItems,
                                    paymentMethod: result,
                                  );

                                  cart.clearCart();

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Vente enregistrée avec succès',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.account_balance_wallet),
                              label: const Text(
                                'ENCAISSER',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  final ProductCategory selectedCategory;
  final ValueChanged<ProductCategory> onCategorySelected;

  const _CategoryTabs({
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (ProductCategory.plats, 'Plats', Icons.restaurant),
      (ProductCategory.boissons, 'Boissons', Icons.local_drink_outlined),
      (ProductCategory.desserts, 'Desserts', Icons.icecream_outlined),
      (ProductCategory.autres, 'Autres', Icons.more_horiz),
    ];

    return Row(
      children: tabs.map((tab) {
        final category = tab.$1;
        final selected = category == selectedCategory;

        return Expanded(
          child: Container(
            height: 62,
            margin: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => onCategorySelected(category),
              icon: Icon(tab.$3),
              label: Text(
                tab.$2,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: selected ? AppTheme.primary : Colors.white,
                foregroundColor:
                selected ? Colors.white : const Color(0xFF111827),
                elevation: 0,
                side: BorderSide(
                  color: selected ? AppTheme.primary : const Color(0xFFEDEDED),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: product.imagePath != null
                    ? Image.file(
                  File(product.imagePath!),
                  fit: BoxFit.cover,
                )
                    : Container(
                  color: const Color(0xFFF3F4F6),
                  child: const Center(
                    child: Icon(
                      Icons.fastfood,
                      size: 56,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: Column(
                children: [
                  Text(
                    product.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatGnf(product.price),
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final String itemName;
  final int unitPrice;
  final int quantity;
  final int total;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onDelete;

  const _CartItemTile({
    required this.itemName,
    required this.unitPrice,
    required this.quantity,
    required this.total,
    required this.onDecrease,
    required this.onIncrease,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 28,
          backgroundColor: Color(0xFFFFE7D8),
          child: Icon(Icons.restaurant, color: AppTheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                itemName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatGnf(unitPrice),
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onDecrease,
          icon: const Icon(Icons.remove),
        ),
        Text(
          '$quantity',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        IconButton(
          onPressed: onIncrease,
          icon: const Icon(Icons.add, color: AppTheme.primary),
        ),
        SizedBox(
          width: 95,
          child: Text(
            formatGnf(total),
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: Colors.red),
        ),
      ],
    );
  }
}