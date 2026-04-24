class SaleItem {
  final String productId;
  final String productName;
  final int quantity;
  final int unitPrice;

  const SaleItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  int get total => quantity * unitPrice;
}