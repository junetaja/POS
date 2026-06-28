import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/providers/stock_movement_provider.dart';
import 'package:pos/core/database/repositories/purchases_repository.dart';

final purchasingRepositoryProvider = Provider<PurchasingRepository>((ref) {
  return PurchasingRepository(
    ref.read(databaseProvider),
    ref.read(stockMovementRepositoryProvider),
  );
});
