class PaymentSummary {
  final int paymentMethodId;
  final String paymentMethodName;
  final int totalAmount;
  final int totalTransactions;

  PaymentSummary({
    required this.paymentMethodId,
    required this.paymentMethodName,
    required this.totalAmount,
    required this.totalTransactions,
  });
}
