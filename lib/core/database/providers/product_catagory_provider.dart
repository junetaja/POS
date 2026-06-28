import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/product_repository.dart';

final productCategoryRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.read(databaseProvider));
});

final productCategoryProvider =
    AsyncNotifierProvider<ProductCategoryNotifier, List<Catagory>>(
      ProductCategoryNotifier.new,
    );

class ProductCategoryNotifier extends AsyncNotifier<List<Catagory>> {
  @override
  Future<List<Catagory>> build() async {
    return ref.read(productCategoryRepositoryProvider).getAllCatagories();
  }

  Future<void> refreshData() async {
    state = const AsyncLoading();

    state = AsyncData(
      await ref.read(productCategoryRepositoryProvider).getAllCatagories(),
    );
  }
}

final selectedCategoryIdProvider = StateProvider<int>((ref) => 0);
