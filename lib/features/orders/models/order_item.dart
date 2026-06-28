import 'package:pos/features/cart/models/cart_item.dart';

class OrderItem {
  final int id;
  final String name;
  final String orderType;
  final String category;
  final String tableNumber; // Hanya relevan untuk Dine In
  final DateTime time;
  final CartItem? cart;

  OrderItem({
    required this.id,
    required this.name,
    required this.orderType,
    required this.tableNumber,
    required this.time,
    this.cart,
    required this.category,
  });

  OrderItem copyWith({
    String? name,
    String? orderType,
    String? tableNumber,
    DateTime? time,
    CartItem? cart,
    String? category,
    int? id,
  }) {
    return OrderItem(
      id: id ?? this.id,
      name: name ?? this.name,
      orderType: orderType ?? this.orderType,
      tableNumber: tableNumber ?? this.tableNumber,
      time: time ?? this.time,
      cart: cart ?? this.cart,
      category: category ?? this.category,
    );
  }

  // double get total => cart.quantity * cart.price;
}
