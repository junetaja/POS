class ReceiptItem {
  final String name;
  final int qty;
  final int price;
  final int subtotal;

  ReceiptItem({
    required this.name,
    required this.qty,
    required this.price,
    required this.subtotal,
  });
}

class ReceiptData {
  final String invoiceNo;
  final String orderType;
  final String paymentMethod;
  final int grandTotal;
  final int tax;
  final DateTime createdAt;
  final List<ReceiptItem> items;

  ReceiptData({
    required this.invoiceNo,
    required this.orderType,
    required this.paymentMethod,
    required this.grandTotal,
    required this.tax,
    required this.createdAt,
    required this.items,
  });
}
