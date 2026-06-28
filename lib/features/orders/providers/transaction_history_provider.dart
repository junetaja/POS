import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/orders/models/transaction_filter.dart';

final invoiceSearchProvider = StateProvider<String>((ref) => '');

final transactionFilterProvider = StateProvider<TransactionFilter>(
  (ref) => const TransactionFilter(),
);
