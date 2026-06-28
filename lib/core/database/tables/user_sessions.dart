import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/users.dart';

class UserSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get token => text()();
  DateTimeColumn get expiredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}
