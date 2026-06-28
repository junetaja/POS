import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/products.dart';
import 'package:pos/core/database/tables/order_type.dart';

class ProductPrices extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get productId => integer().references(Products, #id)();

  IntColumn get orderTypeId => integer().references(OrderType, #id)();

  IntColumn get price => integer()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
