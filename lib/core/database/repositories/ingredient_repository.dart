import 'package:drift/drift.dart';
import 'package:pos/core/database/app_database.dart';

class IngredientRepository {
  final AppDatabase db;

  IngredientRepository(this.db);

  Future<List<Ingredient>> getAll() {
    return (db.select(
      db.ingredients,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  Future<int> create(IngredientsCompanion ingredient) {
    return db.into(db.ingredients).insert(ingredient);
  }

  Future<bool> updateIngredient(Ingredient ingredient) {
    return db.update(db.ingredients).replace(ingredient);
  }

  Future<int> delete(int id) {
    return (db.delete(db.ingredients)..where((i) => i.id.equals(id))).go();
  }

  Future<List<Ingredient>> getLowStock() async {
    final ingredients = await db.select(db.ingredients).get();

    return ingredients.where((e) => e.currentStock <= e.minimumStock).toList();
  }
}
