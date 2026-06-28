import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/ingredients.dart';
import 'package:pos/core/database/tables/users.dart';

class StockMovement extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ingredientsId => integer().references(Ingredients, #id)();
  TextColumn get type => text()();
  IntColumn get quantity => integer()();
  TextColumn get notes => text()();
  IntColumn get createdBy => integer().references(Users, #id)();
  DateTimeColumn get createdAt => dateTime()();
}
