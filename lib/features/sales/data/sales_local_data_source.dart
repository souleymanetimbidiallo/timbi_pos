import '../../../core/database/app_database.dart';
import '../domain/sale.dart';
import '../domain/sale_item.dart';

class SalesLocalDataSource {
  final AppDatabase database;

  SalesLocalDataSource({
    required this.database,
  });

  Future<void> insertSale(Sale sale) async {
    final db = await database.database;

    await db.transaction((txn) async {
      await txn.insert('sales', {
        'id': sale.id,
        'created_at': sale.createdAt.toIso8601String(),
        'total': sale.total,
        'payment_method': sale.paymentMethod.name,
      });

      for (final item in sale.items) {
        await txn.insert('sale_items', {
          'sale_id': sale.id,
          'product_id': item.productId,
          'product_name': item.productName,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
        });
      }
    });
  }

  Future<List<Sale>> getSales() async {
    final db = await database.database;

    final saleRows = await db.query(
      'sales',
      orderBy: 'created_at DESC',
    );

    final sales = <Sale>[];

    for (final saleRow in saleRows) {
      final itemRows = await db.query(
        'sale_items',
        where: 'sale_id = ?',
        whereArgs: [saleRow['id']],
      );

      final items = itemRows.map((row) {
        return SaleItem(
          productId: row['product_id'] as String,
          productName: row['product_name'] as String,
          quantity: row['quantity'] as int,
          unitPrice: row['unit_price'] as int,
        );
      }).toList();

      sales.add(
        Sale(
          id: saleRow['id'] as String,
          createdAt: DateTime.parse(saleRow['created_at'] as String),
          total: saleRow['total'] as int,
          paymentMethod: saleRow['payment_method'] == 'cash'
              ? SalePaymentMethod.cash
              : SalePaymentMethod.mobileMoney,
          items: items,
        ),
      );
    }

    return sales;
  }
}