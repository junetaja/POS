import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/ingredients.dart';
import 'package:pos/core/database/tables/products.dart';

class Recipes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get ingredientId => integer().references(Ingredients, #id)();
  IntColumn get quantity => integer()();
  DateTimeColumn get createdAt => dateTime()();
}
