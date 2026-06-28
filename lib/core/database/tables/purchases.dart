import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/users.dart';

class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get purchaseDate => dateTime()();

  TextColumn get invoiceNo => text()();

  IntColumn get supplierId => integer().nullable()();

  TextColumn get status => text()();

  IntColumn get totalAmount => integer()();

  IntColumn get createdBy => integer().references(Users, #id)();

  DateTimeColumn get createdAt => dateTime()();
}
