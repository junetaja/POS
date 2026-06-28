import 'package:pos/core/database/app_database.dart';
import 'package:pos/features/recipes/models/recipe_component.dart';

class RecipeRepository {
  final AppDatabase db;

  RecipeRepository(this.db);

  Future<int> createRecipe(RecipeHeadersCompanion recipe) {
    return db.into(db.recipeHeaders).insert(recipe);
  }

  Future<int> addRecipeDetail(RecipeDetailsCompanion detail) {
    return db.into(db.recipeDetails).insert(detail);
  }

  Future<List<RecipeComponent>> getRecipeDetails(int recipeId) async {
    final details = await (db.select(
      db.recipeDetails,
    )..where((r) => r.recipeId.equals(recipeId))).get();

    List<RecipeComponent> result = [];

    for (final item in details) {
      if (item.ingredientId != null) {
        final ingredient = await (db.select(
          db.ingredients,
        )..where((i) => i.id.equals(item.ingredientId!))).getSingle();

        result.add(
          RecipeComponent(
            ingredientId: ingredient.id,
            name: ingredient.name,
            quantity: item.quantity,
            unit: item.unit,
            isSubRecipe: false,
          ),
        );
      }

      if (item.childRecipeId != null) {
        final recipe = await (db.select(
          db.recipeHeaders,
        )..where((r) => r.id.equals(item.childRecipeId!))).getSingle();

        result.add(
          RecipeComponent(
            name: recipe.name,
            quantity: item.quantity,
            unit: item.unit,
            isSubRecipe: true,
          ),
        );
      }
    }

    return result;
  }

  Future<RecipeHeader?> getRecipeByProduct(int productId) async {
    return (db.select(
      db.recipeHeaders,
    )..where((r) => r.productId.equals(productId))).getSingleOrNull();
  }

  Future<Map<int, double>> explodeRecipe(
    int recipeId,
    double multiplier,
  ) async {
    final Map<int, double> ingredients = {};

    await _explode(recipeId, multiplier, ingredients);

    return ingredients;
  }

  Future<void> _explode(
    int recipeId,
    double multiplier,
    Map<int, double> result,
  ) async {
    final details = await (db.select(
      db.recipeDetails,
    )..where((r) => r.recipeId.equals(recipeId))).get();

    for (final detail in details) {
      if (detail.ingredientId != null) {
        result.update(
          detail.ingredientId!,
          (value) => value + (detail.quantity * multiplier),
          ifAbsent: () => detail.quantity * multiplier,
        );
      }

      if (detail.childRecipeId != null) {
        await _explode(
          detail.childRecipeId!,
          detail.quantity * multiplier,
          result,
        );
      }
    }
  }
}
