import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/product.dart';

class ProductFormDialog extends StatefulWidget {
  final Product? product;

  const ProductFormDialog({
    super.key,
    this.product,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();

  ProductCategory selectedCategory = ProductCategory.plats;
  bool isActive = true;

  bool get isEditMode => widget.product != null;

  bool get canSave {
    return nameController.text.trim().isNotEmpty &&
        int.tryParse(priceController.text.trim()) != null;
  }

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    if (product != null) {
      nameController.text = product.name;
      priceController.text = product.price.toString();
      selectedCategory = product.category;
      isActive = product.isActive;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }

  String _categoryLabel(ProductCategory category) {
    return switch (category) {
      ProductCategory.plats => 'Plats',
      ProductCategory.boissons => 'Boissons',
      ProductCategory.desserts => 'Desserts',
      ProductCategory.autres => 'Autres',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEditMode ? 'Modifier le produit' : 'Ajouter un produit',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                TextField(
                  controller: nameController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Nom du produit',
                    hintText: 'Ex : Riz sauce',
                    prefixIcon: const Icon(Icons.fastfood),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Prix',
                    hintText: 'Ex : 15000',
                    suffixText: 'GNF',
                    prefixIcon: const Icon(Icons.payments_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<ProductCategory>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Catégorie',
                    prefixIcon: const Icon(Icons.category_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  items: ProductCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(_categoryLabel(category)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedCategory = value);
                  },
                ),

                const SizedBox(height: 16),

                SwitchListTile(
                  value: isActive,
                  onChanged: (value) => setState(() => isActive = value),
                  title: const Text(
                    'Produit actif',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Un produit désactivé n’apparaît pas dans la caisse.',
                  ),
                  activeColor: AppTheme.primary,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: FilledButton.icon(
                    onPressed: canSave
                        ? () {
                      final product = Product(
                        id: widget.product?.id ??
                            DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                        name: nameController.text.trim(),
                        price: int.parse(priceController.text.trim()),
                        category: selectedCategory,
                        isActive: isActive,
                        imagePath: widget.product?.imagePath,
                      );

                      Navigator.pop(context, product);
                    }
                        : null,
                    icon: const Icon(Icons.save),
                    label: Text(
                      isEditMode ? 'ENREGISTRER LES MODIFICATIONS' : 'ENREGISTRER',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}