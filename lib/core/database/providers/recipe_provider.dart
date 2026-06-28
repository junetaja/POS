import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/recipe_repository.dart';
import 'package:pos/features/recipes/models/recipe_component.dart';

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepository(ref.read(databaseProvider));
});

final recipeDetailsProvider = FutureProvider.family<List<RecipeComponent>, int>(
  (ref, recipeId) {
    return ref.read(recipeRepositoryProvider).getRecipeDetails(recipeId);
  },
);

final productRecipeProvider = FutureProvider.family<RecipeHeader?, int>((
  ref,
  productId,
) {
  return ref.read(recipeRepositoryProvider).getRecipeByProduct(productId);
});

final recipeExplosionProvider =
    FutureProvider.family<Map<int, double>, ({int recipeId, double qty})>((
      ref,
      params,
    ) {
      return ref
          .read(recipeRepositoryProvider)
          .explodeRecipe(params.recipeId, params.qty);
    });
