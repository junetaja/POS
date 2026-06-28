import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/ingredient_repository.dart';

final ingredientRepositoryProvider = Provider<IngredientRepository>((ref) {
  return IngredientRepository(ref.read(databaseProvider));
});

final ingredientsProvider = FutureProvider<List<Ingredient>>((ref) {
  return ref.read(ingredientRepositoryProvider).getAll();
});

final lowStockIngredientsProvider = FutureProvider<List<Ingredient>>((ref) {
  return ref.read(ingredientRepositoryProvider).getLowStock();
});
