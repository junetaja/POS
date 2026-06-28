import 'package:drift/drift.dart';

class AuditLog extends Table {
  IntColumn get id => integer().autoIncrement()();
}
