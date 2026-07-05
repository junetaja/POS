import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/orders.dart';
import 'package:pos/core/database/tables/payment_method.dart';
import 'package:pos/core/database/tables/users.dart';

class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().references(Orders, #id)();
  IntColumn get paymentMethodId => integer().references(PaymentMethods, #id)();
  IntColumn get createdBy => integer().references(Users, #id)();
  IntColumn get discount => integer()();
  IntColumn get amount => integer()();
  IntColumn get cash => integer().nullable()();
  DateTimeColumn get paidAt => dateTime()();
}
