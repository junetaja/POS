// Provider hanya:
//
// Loading
// Error
// Refresh
// Selected Item
// Search Text
// UI State

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/payment_repository.dart';

final paymentMethodRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.read(databaseProvider));
});

final paymentMethodProvider =
    AsyncNotifierProvider<PaymentMethodNotifier, List<PaymentMethod>>(
      PaymentMethodNotifier.new,
    );

class PaymentMethodNotifier extends AsyncNotifier<List<PaymentMethod>> {
  @override
  Future<List<PaymentMethod>> build() async {
    return ref.read(paymentMethodRepositoryProvider).getAllPaymentMethods();
  }

  Future<void> refreshData() async {
    state = const AsyncLoading();

    state = AsyncData(
      await ref.read(paymentMethodRepositoryProvider).getAllPaymentMethods(),
    );
  }
}

final paymentMethodsProvider = Provider<List<PaymentMethod>>((ref) {
  final asyncMethods = ref.watch(paymentMethodProvider);

  return asyncMethods.maybeWhen(
    data: (methods) {
      return methods;
    },
    orElse: () => [],
  );
});

final currentPaymentMethodProvider = StateProvider<String>((ref) => '');
