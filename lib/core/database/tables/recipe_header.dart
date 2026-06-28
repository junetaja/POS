import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/products.dart';

class RecipeHeaders extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get isProductRecipe =>
      boolean().withDefault(const Constant(false))();

  IntColumn get productId => integer().nullable().references(Products, #id)();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
