import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/order_type.dart';
import 'package:pos/core/database/tables/table_dine.dart';

class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceNo => text()();
  IntColumn get orderTypeId => integer().references(OrderType, #id)();
  IntColumn get tableId => integer().references(TableDine, #id).nullable()();
  TextColumn get status => text()();
  IntColumn get subTotal => integer()();
  IntColumn get grandTotal => integer()();
  IntColumn get tax => integer()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
