import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cart_item.dart';
import '../../products/domain/product.dart';

final cartControllerProvider =
NotifierProvider<CartController, List<CartItem>>(CartController.new);

class CartController extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    return [];
  }

  int get total {
    return state.fold(0, (sum, item) => sum + item.total);
  }

  int get totalItems {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }

  void addProduct(Product product) {
    final index = state.indexWhere((item) => item.product.id == product.id);

    if (index == -1) {
      state = [
        ...state,
        CartItem(product: product, quantity: 1),
      ];
      return;
    }

    final updated = [...state];
    final currentItem = updated[index];

    updated[index] = currentItem.copyWith(
      quantity: currentItem.quantity + 1,
    );

    state = updated;
  }

  void decreaseProduct(String productId) {
    final index = state.indexWhere((item) => item.product.id == productId);

    if (index == -1) return;

    final updated = [...state];
    final currentItem = updated[index];

    if (currentItem.quantity <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] = currentItem.copyWith(
        quantity: currentItem.quantity - 1,
      );
    }

    state = updated;
  }

  void removeProduct(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void clearCart() {
    state = [];
  }
}