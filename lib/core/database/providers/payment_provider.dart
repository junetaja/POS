// Provider hanya:
//
// Loading
// Error
// Refresh
// Selected Item
// Search Text
// UI State

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/providers/order_provider.dart';
import 'package:pos/core/database/providers/user_provider.dart';
import 'package:pos/core/database/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.read(databaseProvider));
});

final paymentProvider = AsyncNotifierProvider<PaymentNotifier, List<Payment>>(
  PaymentNotifier.new,
);

class PaymentNotifier extends AsyncNotifier<List<Payment>> {
  @override
  Future<List<Payment>> build() async {
    return ref.read(paymentRepositoryProvider).getAllPayment();
  }

  Future<void> refreshData() async {
    state = const AsyncLoading();

    state = AsyncData(
      await ref.read(paymentRepositoryProvider).getAllPayment(),
    );
  }

  Future<void> makePaymentNow({
    required int paymentMethodId,
    required int amount,
    required int cash,
  }) async {
    try {
      print("AMOUNT");
      print(amount);
      late final repos = ref.read(paymentRepositoryProvider);

      final payment = PaymentsCompanion.insert(
        orderId: ref.read(currentOrderIdProvider),
        paymentMethodId: paymentMethodId,
        createdBy: ref.read(userIdProvider),
        discount: 0,
        cash: Value(cash),
        amount: amount,
        paidAt: DateTime.now(),
      );
      await repos.insertPayment(payment);

      await ref
          .read(orderRepositoryProvider)
          .orderPaid(ref.read(currentOrderIdProvider));
    } catch (err, stackTrace) {
      print("ERRORR PAYMENNT ==> $err");
      print("ERRORR 2 PAYMENNT ==> $stackTrace");
    }
  }
}

final calculateCashProvider = StateProvider<int>((ref) => 0);
final cashPaymentProvider = StateProvider<int>((ref) => 0);
