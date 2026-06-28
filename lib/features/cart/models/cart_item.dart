class CartItem {
  final int productId;
  final String name;
  final int qty;
  final int price;
  final int basePrice;
  final int discount;

  CartItem({
    required this.name,
    required this.qty,
    required this.price,
    required this.basePrice,
    required this.productId,
    required this.discount,
  });

  CartItem copyWith({
    int? productId,
    String? name,
    int? qty,
    int? price,
    int? basePrice,
    int? discount,
  }) {
    return CartItem(
      name: name ?? this.name,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      basePrice: basePrice ?? this.basePrice,
      productId: productId ?? this.productId,
      discount: discount ?? this.discount,
    );
  }
}
