import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/order_provider.dart';
import 'package:pos/features/orders/models/order_summary.dart';
import 'package:pos/features/orders/providers/transaction_history_provider.dart';

final transactionHistoryProvider = FutureProvider<List<OrderSummary>>((
  ref,
) async {
  final repo = ref.watch(orderRepositoryProvider);

  final filter = ref.watch(transactionFilterProvider);

  return repo.getOrders(
    invoiceNo: filter.invoiceNo,
    status: filter.status,
    startDate: filter.startDate,
    endDate: filter.endDate,
  );
});
