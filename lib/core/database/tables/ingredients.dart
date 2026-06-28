import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/units.dart';

class Ingredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get unitId => integer().references(Units, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  IntColumn get averageUnitCost => integer().withDefault(const Constant(0))();
  IntColumn get currentStock => integer()();
  IntColumn get minimumStock => integer()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get createdAt => dateTime()();
}
