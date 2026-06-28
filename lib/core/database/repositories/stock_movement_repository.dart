import 'package:drift/drift.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/repositories/recipe_repository.dart';
import 'package:pos/core/database/tables/stock_movements.dart';

class StockMovementRepository {
  final AppDatabase db;
  final RecipeRepository recipeRepository;

  StockMovementRepository(this.db, this.recipeRepository);

  Future<void> addMovement({
    required int ingredientId,
    required StockMovementType type,
    required double quantity,
    required double beforeStock,
    required double afterStock,
    required int createdBy,
    int? referenceId,
    String? notes,
  }) async {
    await db
        .into(db.stockMovements)
        .insert(
          StockMovementsCompanion.insert(
            ingredientId: ingredientId,
            movementType: type.value,
            quantity: quantity,
            beforeStock: beforeStock,
            afterStock: afterStock,
            referenceId: Value(referenceId),
            notes: Value(notes),
            createdBy: createdBy,
          ),
        );
  }

  Future<void> updateStock({
    required int ingredientId,
    required double qtyChange,
    required StockMovementType type,
    required int createdBy,
    int? referenceId,
  }) async {
    final ingredient = await (db.select(
      db.ingredients,
    )..where((i) => i.id.equals(ingredientId))).getSingle();

    final before = ingredient.currentStock;

    final after = before + qtyChange;

    await (db.update(db.ingredients)..where((i) => i.id.equals(ingredientId)))
        .write(IngredientsCompanion(currentStock: Value(after.toInt())));

    await addMovement(
      ingredientId: ingredientId,
      type: type,
      quantity: qtyChange,
      beforeStock: before.toDouble(),
      afterStock: after,
      referenceId: referenceId,
      createdBy: createdBy,
    );
  }

  Future<void> receivePurchase(int purchaseId) async {
    final items = await (db.select(
      db.purchaseItems,
    )..where((p) => p.purchaseId.equals(purchaseId))).get();

    for (final item in items) {
      await updateStock(
        ingredientId: item.ingredientId,
        qtyChange: item.quantity.toDouble(),
        type: StockMovementType.purchase,
        referenceId: purchaseId,
        createdBy: 1,
      );
    }
  }

  Future<void> processOrderStock(int orderId, int createdBy) async {
    final orderItems = await (db.select(
      db.orderItems,
    )..where((o) => o.orderId.equals(orderId))).get();

    for (final item in orderItems) {
      final recipe = await recipeRepository.getRecipeByProduct(item.productId);

      if (recipe == null) continue;

      final exploded = await recipeRepository.explodeRecipe(
        recipe.id,
        item.quantity.toDouble(),
      );

      for (final entry in exploded.entries) {
        await updateStock(
          ingredientId: entry.key,
          qtyChange: -entry.value,
          type: StockMovementType.sale,
          referenceId: orderId,
          createdBy: createdBy,
        );
      }
    }
  }

  Future<List<StockMovement>> getByIngredient(int ingredientId) {
    return (db.select(
      db.stockMovements,
    )..where((s) => s.ingredientId.equals(ingredientId))).get();
  }
}
