import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/products/models/product_item.dart';

final productProviderState =
    StateNotifierProvider<ProductNotifier, List<ProductItem>>(
      (ref) => ProductNotifier(),
    );

class ProductNotifier extends StateNotifier<List<ProductItem>> {
  ProductNotifier()
    : super([
        ProductItem(
          category: 'Minuman',
          name: 'Jeruk Peras Ice/Hot',
          price: 8000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Minuman',
          name: 'Teh Manis Ice/Hot',
          price: 5000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Minuman',
          name: 'Air Mineral',
          price: 5000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Soto',
          name: 'Lamongan Campur Nasi',
          price: 6000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Soto',
          name: 'Lamongan Campur Lontong',
          price: 6000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Soto',
          name: 'Lamongan Istimewa Kampung',
          price: 12000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Soto',
          name: 'Lamongan Istimewa Negeri',
          price: 13000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Soto',
          name: 'Nasi',
          price: 5000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Soto',
          name: 'Lontong',
          price: 5000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Sate Usus',
          price: 4000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Sate Ati',
          price: 4000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Sate Telur Puyuh',
          price: 4000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Bacem Tahu',
          price: 3000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Bacem Tempe',
          price: 4000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Bakwan Sayur',
          price: 2000,
          image: 'assets/images/es_jeruk.png',
        ),
        ProductItem(
          category: 'Condiments',
          name: 'Bakwan Jagung',
          price: 3000,
          image: 'assets/images/es_jeruk.png',
        ),
      ]);

  void setProducts(List<ProductItem> products) {
    state = products;
  }

  void resetProducts() {
    final allProducts = [
      ProductItem(
        category: 'Minuman',
        name: 'Jeruk Peras Ice/Hot',
        price: 8000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Minuman',
        name: 'Teh Manis Ice/Hot',
        price: 5000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Minuman',
        name: 'Air Mineral',
        price: 5000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Soto',
        name: 'Lamongan Campur Nasi',
        price: 6000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Soto',
        name: 'Lamongan Campur Lontong',
        price: 6000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Soto',
        name: 'Lamongan Istimewa Kampung',
        price: 12000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Soto',
        name: 'Lamongan Istimewa Negeri',
        price: 13000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Soto',
        name: 'Nasi',
        price: 5000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Soto',
        name: 'Lontong',
        price: 5000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Sate Usus',
        price: 4000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Sate Ati',
        price: 4000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Sate Telur Puyuh',
        price: 4000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Bacem Tahu',
        price: 3000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Bacem Tempe',
        price: 4000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Bakwan Sayur',
        price: 2000,
        image: 'assets/images/es_jeruk.png',
      ),
      ProductItem(
        category: 'Condiments',
        name: 'Bakwan Jagung',
        price: 3000,
        image: 'assets/images/es_jeruk.png',
      ),
    ];
    // ... (other products)
    state = allProducts;
  }

  void filterByCategory(String category) {
    state = state.where((product) => product.category == category).toList();
  }

  void clearFilter(List<ProductItem> allProducts) {
    state = allProducts;
  }
}
