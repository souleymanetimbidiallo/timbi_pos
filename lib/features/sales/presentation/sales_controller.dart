import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../cart/domain/cart_item.dart';
import '../data/sales_local_data_source.dart';
import '../domain/sale.dart';
import '../domain/sale_item.dart';

final salesLocalDataSourceProvider = Provider<SalesLocalDataSource>((ref) {
  return SalesLocalDataSource(
    database: AppDatabase.instance,
  );
});

final salesControllerProvider =
AsyncNotifierProvider<SalesController, List<Sale>>(SalesController.new);

class SalesController extends AsyncNotifier<List<Sale>> {
  @override
  Future<List<Sale>> build() async {
    final dataSource = ref.read(salesLocalDataSourceProvider);
    return dataSource.getSales();
  }

  int get todayTotal {
    final sales = state.value ?? [];
    return sales.fold(0, (sum, sale) => sum + sale.total);
  }

  int get todaySalesCount {
    return state.value?.length ?? 0;
  }

  Future<void> createSale({
    required List<CartItem> cartItems,
    required SalePaymentMethod paymentMethod,
  }) async {
    if (cartItems.isEmpty) return;

    final saleItems = cartItems.map((item) {
      return SaleItem(
        productId: item.product.id,
        productName: item.product.name,
        quantity: item.quantity,
        unitPrice: item.product.price,
      );
    }).toList();

    final total = saleItems.fold(0, (sum, item) => sum + item.total);

    final sale = Sale(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      items: saleItems,
      total: total,
      paymentMethod: paymentMethod,
    );

    final dataSource = ref.read(salesLocalDataSourceProvider);
    await dataSource.insertSale(sale);

    final currentSales = state.value ?? [];
    state = AsyncData([sale, ...currentSales]);
  }
}