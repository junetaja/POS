import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/providers/recipe_provider.dart';
import 'package:pos/core/database/repositories/stock_movement_repository.dart';

final stockMovementRepositoryProvider = Provider<StockMovementRepository>((
  ref,
) {
  return StockMovementRepository(
    ref.read(databaseProvider),
    ref.read(recipeRepositoryProvider),
  );
});

final stockMovementsProvider = FutureProvider.family<List<StockMovement>, int>((
  ref,
  ingredientId,
) {
  return ref
      .read(stockMovementRepositoryProvider)
      .getByIngredient(ingredientId);
});
