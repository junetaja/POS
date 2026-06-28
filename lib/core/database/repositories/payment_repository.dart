import 'package:pos/core/database/app_database.dart';

// Repository bertugas:
//
// CRUD
// Query
// Join
// Filter
// Sync API
// Business Rule

class PaymentRepository {
  final AppDatabase db;

  PaymentRepository(this.db);

  Future<List<PaymentMethod>> getAllPaymentMethods() {
    final query = db.select(db.paymentMethods);
    query.where((tbl) => tbl.isActive.equals(true));

    return query.get();
  }

  Future<List<Payment>> getAllPayment() {
    final query = db.select(db.payments);

    return query.get();
  }

  Future<void> insertPayment(PaymentsCompanion payment) async {
    await db.transaction(() async {
      print("BISMILLAH MASUK");
      print(payment);
      print(await db.into(db.payments).insert(payment));
      print("============== BISMILLAH MASUK ==============");
    });
  }
}
