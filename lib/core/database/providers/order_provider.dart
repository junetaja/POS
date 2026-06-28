import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/order_repository.dart';
import 'package:pos/features/cart/models/cart_item.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/settings/providers/receipt_data_service_provider.dart';

// Provider hanya:
//
// Loading
// Error
// Refresh
// Selected Item
// Search Text
// UI State

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.read(databaseProvider));
});

final orderProvider = AsyncNotifierProvider<OrderNotifier, List<Order>>(
  OrderNotifier.new,
);

class OrderNotifier extends AsyncNotifier<List<Order>> {
  @override
  Future<List<Order>> build() async {
    return ref.read(orderRepositoryProvider).getAllOrder();
  }

  Future<void> refreshData() async {
    state = const AsyncLoading();

    state = AsyncData(await ref.read(orderRepositoryProvider).getAllOrder());
  }

  Future<void> makeOrder({
    required String paymentMethod,
    required int cash,
    required OrdersCompanion order,
    required List<CartItem> items,
  }) async {
    try {
      late final repos = ref.read(orderRepositoryProvider);

      final orderId = ref.read(currentOrderIdProvider.notifier).state =
          await repos.insertAndGetOrderId(order);

      print("orderId ====>>> $orderId");

      state = const AsyncLoading();

      final mapCartItem = items.map((item) {
        return OrderItem(
          id: 0,
          orderId: orderId,
          productId: item.productId,
          quantity: item.qty,
          price: item.basePrice,
          discount: item.discount,
          subTotal: item.basePrice * item.qty,
          createdAt: DateTime.now(),
        );
      }).toList();

      print("insertOrderDB ==> $mapCartItem");
      await repos.insertOrderDB(mapCartItem);

      final printService = await ref
          .read(orderRepositoryProvider)
          .getReceiptData(orderId);

      print("GET DATA RECEIPT");
      print(printService.createdAt);
      print(printService.grandTotal);
      print(printService.orderType);
      print(printService.items.length);
      print(printService.items);
      print("=============== GET DATA RECEIPT ===============");
      // await ref
      //     .read(printerServiceProvider)
      //     .printReceipt(paymentMethod, cash, printService);
    } catch (err, stackTrace) {
      print("ERRORR ==> $err");
      print("ERRORR 2 ==> $stackTrace");
    }
    state = const AsyncData([]);
  }

  Future<void> cancelledOrder(String invoiceNum) async {
    try {
      late final repos = ref.read(orderRepositoryProvider);
      repos.orderCancelled(invoiceNum);
    } catch (err, stackTrace) {
      print("ERRORR UPDATE CANCCELED ORDER ==> $err");
      print("ERRORR UPDATE CANCCELED ORDER ==> $stackTrace");
    }
  }

  Future<void> updateAllUnpaidOrder() async {
    try {
      late final repos = ref.read(orderRepositoryProvider);
      repos.updateAllUnpaidOrder();
    } catch (err, stackTrace) {
      print("ERRORR UPDATE UNPAID ORDER ==> $err");
      print("ERRORR UPDATE UNPAID ORDER ==> $stackTrace");
    }
  }
}

final currentOrderIdProvider = StateProvider<int>((ref) => 0);
