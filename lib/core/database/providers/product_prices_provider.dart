import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/product_prices_repository.dart';

final productPriceRepositoryProvider = Provider<ProductPriceRepository>((ref) {
  return ProductPriceRepository(ref.read(databaseProvider));
});

final productPricesProvider = FutureProvider.family<List<ProductPrice>, int>((
  ref,
  productId,
) async {
  return ref.read(productPriceRepositoryProvider).getByProduct(productId);
});
