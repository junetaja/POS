import 'package:drift/drift.dart';

class PrinterSettings extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get printerName => text()();

  TextColumn get macAddress => text()();

  DateTimeColumn get connectedAt => dateTime()();
}
