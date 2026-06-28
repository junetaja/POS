class OrderSummary {
  final int id;
  final String invoiceNo;
  final String orderType;
  final String status;
  final int grandTotal;
  final DateTime createdAt;

  OrderSummary({
    required this.id,
    required this.invoiceNo,
    required this.orderType,
    required this.status,
    required this.grandTotal,
    required this.createdAt,
  });
}
