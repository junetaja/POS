class ProductItem {
  final String category;
  final String name;
  final int price;
  final String image;

  ProductItem({
    required this.category,
    required this.name,
    required this.price,
    required this.image,
  });

  ProductItem copyWith({
    String? category,
    String? name,
    int? price,
    String? image,
  }) {
    return ProductItem(
      category: category ?? this.category,
      name: name ?? this.name,
      price: price ?? this.price,
      image: image ?? this.image,
    );
  }
}
