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

final productProvider =
    AsyncNotifierProvider<ProductNotifier, List<ProductWithPrice>>(
      ProductNotifier.new,
    );

class ProductNotifier extends AsyncNotifier<List<ProductWithPrice>> {
  @override
  Future<List<ProductWithPrice>> build() async {
    return ref
        .read(productPriceRepositoryProvider)
        .getProductsByOrderType(ref.watch(newOrderProvider).id);
  }

  Future<void> refreshData() async {
    state = const AsyncLoading();

    state = AsyncData(
      await ref
          .read(productPriceRepositoryProvider)
          .getProductsByOrderType(ref.watch(newOrderProvider).id),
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
    state = await AsyncValue.guard(
      () => ref
          .read(productPriceRepositoryProvider)
          .getProductsByOrderType(ref.watch(newOrderProvider).id),
    );
  }

  Future<void> deleteProduct(int productId) async {
    await ref.read(productRepositoryProvider).deleteProduct(productId);
    state = await AsyncValue.guard(
      () => ref
          .read(productPriceRepositoryProvider)
          .getProductsByOrderType(ref.watch(newOrderProvider).id),
    );
  }

  Future<void> refresh() async {
    final orderType = ref.watch(newOrderProvider);
    print("orderType");
    print(orderType);
    final searchKeyword = ref.watch(searchProvider).toLowerCase();
    print("searchKeyword");
    print(searchKeyword);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
    print("selectedCategoryId");
    print(selectedCategoryId);

    final products = await ref
        .read(productPriceRepositoryProvider)
        .getProductsByOrderType(orderType.id);

    products.where((item) {
      final matchesCategory =
          selectedCategoryId == 0 ||
          item.product.categoryId == selectedCategoryId;

      final matchesSearch = item.product.name.toLowerCase().contains(
        searchKeyword,
      );

      return matchesCategory && matchesSearch;
    }).toList();
  }
}

final searchProvider = StateProvider<String>((ref) => "");

final searchProductProvider = Provider<AsyncValue<List<ProductWithPrice>>>((
  ref,
) {
  final searchKeyword = ref.watch(searchProvider).toLowerCase();
  final productAsync = ref.watch(productProvider);

  return productAsync.whenData((productList) {
    return productList.where((p) {
      return p.product.name.toLowerCase().contains(searchKeyword);
    }).toList();
  });
});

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
