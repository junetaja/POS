class OrderSummary {
  final int id;
  final String invoiceNo;
  final String orderType;
  final String paymentMethod;
  final String status;
  final int grandTotal;
  final int amount;
  final DateTime createdAt;
  final DateTime paidAt;

  OrderSummary({
    required this.id,
    required this.invoiceNo,
    required this.orderType,
    required this.paymentMethod,
    required this.status,
    required this.grandTotal,
    required this.amount,
    required this.createdAt,
    required this.paidAt,
  });
}
