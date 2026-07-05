import 'dart:ffi';

import 'package:drift/drift.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/features/orders/models/order_summary.dart';
import 'package:pos/features/orders/models/receipt_item.dart';

// Repository bertugas:
//
// CRUD
// Query
// Join
// Filter
// Sync API
// Business Rule

class OrderRepository {
  final AppDatabase db;

  OrderRepository(this.db);

  Future<List<OrderTypeData>> getAllOrderType() {
    final query = db.select(db.orderType);
    query.where((tbl) => tbl.isActive.equals(true));

    return query.get();
  }

  Future<int> insertAndGetOrderId(OrdersCompanion order) async {
    return db.into(db.orders).insert(order);
  }

  Future<void> insertOrderDB(List<OrderItem> items) async {
    try {
      await db.transaction(() async {
        print("insertOrder ==> $items");
        final cartItems = items.map((item) {
          return OrderItemsCompanion.insert(
            orderId: item.orderId,
            productId: item.productId,
            quantity: item.quantity,
            price: item.price,
            discount: item.discount,
            subTotal: item.subTotal,
            createdAt: DateTime.now(),
          );
        }).toList();
        await db.batch((batch) {
          batch.insertAll(db.orderItems, cartItems);
        });
      });
    } catch (err, stackTrace) {
      print("================ ORDER REPOS =============");
      print("ERRORR REPOS ==> $err");
      print("ERRORR 2 REPOS ==> $stackTrace");
      print("================ ORDER REPOS =============");
    }
  }

  Future<List<Order>> getOrderById(Int orderId) {
    final query = db.select(db.orders);

    query.where((tbl) => tbl.id.equals(orderId as int));

    return query.get();
  }

  Future<List<Order>> getAllOrder() {
    final query = db.select(db.orders);

    return query.get();
  }

  Future<List<OrderSummary>> getOrders({
    String? invoiceNo,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final query = db.select(db.orders).join([
      innerJoin(db.orderType, db.orderType.id.equalsExp(db.orders.orderTypeId)),
      innerJoin(db.payments, db.payments.orderId.equalsExp(db.orders.id)),
      innerJoin(
        db.paymentMethods,
        db.paymentMethods.id.equalsExp(db.payments.paymentMethodId),
      ),
    ]);

    if (invoiceNo != null && invoiceNo.isNotEmpty) {
      query.where(db.orders.invoiceNo.like('%$invoiceNo%'));
    }

    if (status != null && status.isNotEmpty) {
      query.where(db.orders.status.equals(status));
    }

    if (startDate != null) {
      query.where(db.orders.createdAt.isBiggerOrEqualValue(startDate));
    }

    if (endDate != null) {
      query.where(db.orders.createdAt.isSmallerOrEqualValue(endDate));
    }

    query.orderBy([OrderingTerm.desc(db.orders.createdAt)]);

    final rows = await query.get();

    return rows.map((row) {
      final order = row.readTable(db.orders);
      final orderType = row.readTable(db.orderType);
      final payment = row.readTable(db.payments);
      final paymentMethod = row.readTable(db.paymentMethods);

      return OrderSummary(
        id: order.id,
        invoiceNo: order.invoiceNo,
        orderType: orderType.name,
        paymentMethod: paymentMethod.name,
        status: order.status,
        grandTotal: order.grandTotal,
        amount: payment.cash ?? payment.amount,
        createdAt: order.createdAt,
        paidAt: payment.paidAt,
      );
    }).toList();
  }

  Future<void> orderPaid(int orderId) async {
    await (db.update(db.orders)..where((tbl) => tbl.id.equals(orderId))).write(
      OrdersCompanion(status: Value('PAID')),
    );
  }

  Future<void> orderCancelled(String invoiceNo) async {
    await (db.update(db.orders)
          ..where((tbl) => tbl.invoiceNo.equals(invoiceNo)))
        .write(OrdersCompanion(status: Value('CANCELLED')));
  }

  Future<ReceiptData> getReceiptData(int orderId) async {
    final order = await (db.select(
      db.orders,
    )..where((o) => o.id.equals(orderId))).getSingleOrNull();

    if (order == null) {
      throw Exception('Order tidak ditemukan');
    }

    final itemRows = await (db.select(db.orderItems).join([
      innerJoin(db.products, db.products.id.equalsExp(db.orderItems.productId)),
    ])..where(db.orderItems.orderId.equals(orderId))).get();

    final orderRow = await (db.select(db.orders).join([
      innerJoin(db.orderType, db.orderType.id.equalsExp(db.orders.orderTypeId)),
    ])..where(db.orders.id.equals(orderId))).getSingle();

    final orderType = orderRow.readTable(db.orderType);

    final items = itemRows.map((row) {
      final item = row.readTable(db.orderItems);

      final product = row.readTable(db.products);

      return ReceiptItem(
        price: item.price,
        name: product.name,
        qty: item.quantity,
        subtotal: item.subTotal,
      );
    }).toList();

    return ReceiptData(
      invoiceNo: order.invoiceNo,
      orderType: orderType.name,
      grandTotal: order.grandTotal,
      tax: order.tax,
      createdAt: order.createdAt,
      items: items,
      paymentMethod: orderType.name,
    );
  }

  Future<void> updateAllUnpaidOrder() async {
    await (db.update(db.orders)..where((tbl) => tbl.status.equals('UNPAID')))
        .write(OrdersCompanion(status: Value('PAID')));
  }
}
