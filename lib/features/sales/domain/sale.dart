import 'sale_item.dart';

enum SalePaymentMethod {
  cash,
  mobileMoney,
}

class Sale {
  final String id;
  final DateTime createdAt;
  final List<SaleItem> items;
  final int total;
  final SalePaymentMethod paymentMethod;

  const Sale({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.total,
    required this.paymentMethod,
  });

  int get itemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}