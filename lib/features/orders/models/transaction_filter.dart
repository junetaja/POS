class TransactionFilter {
  final String invoiceNo;
  final String? status;
  final DateTime? startDate;
  final DateTime? endDate;

  const TransactionFilter({
    this.invoiceNo = '',
    this.status,
    this.startDate,
    this.endDate,
  });

  TransactionFilter copyWith({
    String? invoiceNo,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return TransactionFilter(
      invoiceNo: invoiceNo ?? this.invoiceNo,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
