import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/ingredients.dart';
import 'package:pos/core/database/tables/recipe_header.dart';

class RecipeDetails extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get recipeId => integer().references(RecipeHeaders, #id)();

  IntColumn get ingredientId =>
      integer().nullable().references(Ingredients, #id)();

  IntColumn get childRecipeId =>
      integer().nullable().references(RecipeHeaders, #id)();

  RealColumn get quantity => real()();

  TextColumn get unit => text()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
