import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(int productId, String name, int price, int basePrice) {
    final index = state.indexWhere((e) => e.name == name);

    if (index >= 0) {
      final updated = [...state];
      updated[index] = updated[index].copyWith(
        qty: updated[index].qty + 1,
        price: updated[index].price + basePrice,
        basePrice: (updated[index].basePrice >= 0)
            ? updated[index].basePrice
            : updated[index].basePrice,
      );
      state = updated;
    } else {
      state = [
        ...state,
        CartItem(
          productId: productId,
          name: name,
          qty: 1,
          discount: 0,
          price: price,
          basePrice: basePrice,
        ),
      ];
    }
  }

  void removeItem(String name, int basePrice) {
    final index = state.indexWhere((e) => e.name == name);

    if (index >= 0) {
      final updated = [...state];
      if (updated[index].qty > 1) {
        updated[index] = updated[index].copyWith(
          qty: updated[index].qty - 1,
          price: updated[index].price - basePrice,
        );
      } else {
        updated.removeAt(index);
      }
      state = updated;
    }
  }

  int get subtotal => state.fold(0, (sum, item) => sum + item.price);
  int get tax => (subtotal * 0.1).round();
  int get total => subtotal + tax;
}
