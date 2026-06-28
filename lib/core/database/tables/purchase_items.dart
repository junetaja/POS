import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/ingredients.dart';
import 'package:pos/core/database/tables/purchases.dart';

class PurchaseItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get purchaseId => integer().references(Purchases, #id)();

  IntColumn get ingredientId => integer().references(Ingredients, #id)();

  IntColumn get quantity => integer()();

  IntColumn get unitPrice => integer()();

  IntColumn get subTotal => integer()();
}
