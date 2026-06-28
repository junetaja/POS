import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/catagories.dart';

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get categoryId => integer().references(Catagories, #id)();
  TextColumn get description => text()();
  RealColumn get price => real()();
  RealColumn get costPrice => real()();
  BoolColumn get isActive => boolean()();
  TextColumn get image => text().nullable()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}
