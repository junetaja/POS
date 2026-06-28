import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/core/database/providers/product_prices_provider.dart';
import 'package:pos/core/database/repositories/product_repository.dart';
import 'package:pos/features/orders/providers/new_order_provider.dart';
import 'package:pos/features/products/models/product_prices_model.dart'
    hide ProductPrice;

// Provider hanya:
//
// Loading
// Error
// Refresh
// Selected Item
// Search Text
// UI State

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.read(databaseProvider));
});

final productProvider = AsyncNotifierProvider<ProductNotifier, List<Product>>(
  ProductNotifier.new,
);

class ProductNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    return ref.read(productRepositoryProvider).getAllProducts();
  }

  Future<void> refreshData() async {
    state = const AsyncLoading();

    state = AsyncData(
      await ref.read(productRepositoryProvider).getAllProducts(),
    );
  }

  Future<void> saveNewProduct(
    int? productId,
    String productName,
    int categoryId,
    int basePrice,
    Map<int, int> prices,
  ) async {
    final product = ProductsCompanion(
      name: Value(productName),
      categoryId: Value(categoryId),
      description: Value(''),
      price: Value(basePrice.toDouble()),
      costPrice: Value(basePrice.toDouble()),
      createdAt: Value(DateTime.now()),
      isActive: Value(true),
    );

    await ref
        .read(productRepositoryProvider)
        .saveOrUpdateProductPrices(
          productId: productId,
          product: product,
          prices: prices,
        );
  }

  Future<void> deleteProduct(int productId) async {
    await ref.read(productRepositoryProvider).deleteProduct(productId);
    state = await AsyncValue.guard(
      () => ref.read(productRepositoryProvider).getAllProducts(),
    );
  }
}

final searchProvider = StateProvider<String>((ref) => "");

final searchProductProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final searchKeyword = ref.watch(searchProvider).toLowerCase();
  final productAsync = ref.watch(productProvider);

  return productAsync.whenData((productList) {
    return productList.where((p) {
      return p.name.toLowerCase().contains(searchKeyword);
    }).toList();
  });
});

// final finalProductProvider = Provider<List<Product>>((ref) {
//   final searchKeyword = ref.watch(searchProvider).toLowerCase();
//   final productAsync = ref.watch(productProvider);
//   final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
//   final orderTypeId = ref.watch(newOrderProvider);

//   return productAsync.maybeWhen(
//     data: (allProducts) {
//       allProducts.map((item) async {
//         final price = await ref
//             .read(productPriceRepositoryProvider)
//             .getSellingPrice(productId: item.id, orderTypeId: orderTypeId.id);

//         print(
//           'MAPPING => ${item.name}'
//           ' - '
//           '$price on ${orderTypeId.id}',
//         );
//         return Product(
//           id: item.id,
//           name: item.name,
//           categoryId: item.categoryId,
//           description: item.description,
//           price: price.toDouble(),
//           costPrice: item.costPrice,
//           isActive: item.isActive,
//           stock: item.stock,
//           createdAt: item.createdAt,
//         );
//       }).toList();

//       return allProducts.where((product) {
//         // A. Cocokkan Kategori (Jika 0 / 'All Menu', auto true)
//         final matchesCategory =
//             (selectedCategoryId == 0) ||
//             (product.categoryId ==
//                 selectedCategoryId); // Sesuaikan nama field di model Product Anda

//         // B. Cocokkan Search Keyword
//         final matchesSearch = product.name.toLowerCase().contains(
//           searchKeyword,
//         );

//         print('SEARCHING..');
//         return matchesCategory && matchesSearch;
//       }).toList();
//     },
//     orElse: () => [],
//   );
// });

final finalProductProvider = FutureProvider<List<ProductWithPrice>>((
  ref,
) async {
  final orderType = ref.watch(newOrderProvider);

  final searchKeyword = ref.watch(searchProvider).toLowerCase();

  final selectedCategoryId = ref.watch(selectedCategoryIdProvider);

  final products = await ref
      .read(productPriceRepositoryProvider)
      .getProductsByOrderType(orderType.id);

  return products.where((item) {
    final matchesCategory =
        selectedCategoryId == 0 ||
        item.product.categoryId == selectedCategoryId;

    final matchesSearch = item.product.name.toLowerCase().contains(
      searchKeyword,
    );

    return matchesCategory && matchesSearch;
  }).toList();
});
