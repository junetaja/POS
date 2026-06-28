import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/orders.dart';
import 'package:pos/core/database/tables/products.dart';

class OrderItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().references(Orders, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get quantity => integer()();
  TextColumn get notes => text().nullable()();
  IntColumn get price => integer()();
  IntColumn get discount => integer()();
  IntColumn get subTotal => integer()();
  DateTimeColumn get createdAt => dateTime()();
}
