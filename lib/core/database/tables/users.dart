import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/roles.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get rolesId => integer().references(Roles, #id)();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get password => text()();
  TextColumn get mobilePhone => text()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get createdAt => dateTime()();
}
