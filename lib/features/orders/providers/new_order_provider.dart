import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/orders/models/order_item.dart';

final newOrderProvider = StateNotifierProvider<NewOrderNotifier, OrderItem>(
  (ref) => NewOrderNotifier(),
);

class NewOrderNotifier extends StateNotifier<OrderItem> {
  NewOrderNotifier()
    : super(
        OrderItem(
          id: 0,
          name: '',
          orderType: '',
          tableNumber: '',
          time: DateTime.now(),
          category: '',
        ),
      );

  void updateOrder({
    int? id,
    String? name,
    String? orderType,
    String? tableNumber,
    DateTime? time,
    String? category,
  }) {
    state = state.copyWith(
      id: id,
      name: name,
      orderType: orderType,
      tableNumber: tableNumber,
      time: time,
      category: category,
    );
  }

  void resetOrder() {
    state = OrderItem(
      id: 0,
      name: '',
      orderType: '',
      tableNumber: '',
      time: DateTime.now(),
      category: '',
    );
  }
}
