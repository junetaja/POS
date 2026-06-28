import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/dashboard_provider.dart';
import 'package:pos/core/database/repositories/dashboard_payment_summary.dart';
import 'package:pos/core/database/repositories/dashboard_sales_chart.dart';
import 'package:pos/core/database/repositories/dashboard_stats_model.dart';
import 'package:pos/core/database/repositories/dashboard_top_product_model.dart';
import 'package:pos/core/database/repositories/dashborad_date_range_model.dart';

class DashboardRepository {
  final AppDatabase db;

  DashboardRepository(this.db);

  Future<DashboardStats> getStatistics({
    required DateTime start,
    required DateTime end,
  }) async {
    final orders =
        await (db.select(db.orders)..where(
              (o) =>
                  o.createdAt.isBiggerOrEqualValue(start) &
                  o.createdAt.isSmallerOrEqualValue(end) &
                  o.status.isIn(['PAID', 'CANCELLED']),
            ))
            .get();

    final paidOrders = orders.where((o) => o.status == 'PAID').toList();

    final cancelledOrders = orders
        .where((o) => o.status == 'CANCELLED')
        .toList();

    final totalSales = paidOrders.fold<int>(0, (sum, o) => sum + o.grandTotal);

    final totalOrdersPaid = paidOrders.length;

    final totalOrdersCancelled = cancelledOrders.length;

    final paidOrderIds = paidOrders.map((e) => e.id).toList();

    int totalItems = 0;

    if (paidOrderIds.isNotEmpty) {
      final items = await (db.select(
        db.orderItems,
      )..where((oi) => oi.orderId.isIn(paidOrderIds))).get();

      totalItems = items.fold<int>(0, (sum, item) => sum + item.quantity);
    }

    return DashboardStats(
      totalSales: totalSales,
      totalOrdersPaid: totalOrdersPaid,
      totalOrdersCancelled: totalOrdersCancelled,
      totalItems: totalItems,
      averageOrder: totalOrdersPaid == 0
          ? 0
          : (totalSales / totalOrdersPaid).toInt(),
    );
  }

  Future<List<TopProduct>> getTopProducts({
    required DateTime start,
    required DateTime end,
    int limit = 5,
  }) async {
    final query = db.select(db.orderItems).join([
      innerJoin(db.products, db.products.id.equalsExp(db.orderItems.productId)),
      innerJoin(db.orders, db.orders.id.equalsExp(db.orderItems.orderId)),
    ]);

    query.where(
      db.orders.createdAt.isBiggerOrEqualValue(start) &
          db.orders.createdAt.isSmallerOrEqualValue(end) &
          db.orders.status.equals('PAID'),
    );

    final rows = await query.get();

    final Map<int, TopProduct> grouped = {};

    for (final row in rows) {
      final product = row.readTable(db.products);
      final item = row.readTable(db.orderItems);

      if (grouped.containsKey(product.id)) {
        final existing = grouped[product.id]!;

        grouped[product.id] = TopProduct(
          productId: existing.productId,
          name: existing.name,
          quantity: existing.quantity + item.quantity,
          revenue: existing.revenue + item.subTotal,
        );
      } else {
        grouped[product.id] = TopProduct(
          productId: product.id,
          name: product.name,
          quantity: item.quantity,
          revenue: item.subTotal,
        );
      }
    }

    final result = grouped.values.toList();

    result.sort((a, b) => b.quantity.compareTo(a.quantity));

    // return result.take(limit).toList();
    return result.toList();
  }

  Future<int> _salesBetween(DateTime start, DateTime end) async {
    final orders =
        await (db.select(db.orders)..where(
              (o) =>
                  o.createdAt.isBiggerOrEqualValue(start) &
                  o.createdAt.isSmallerThanValue(end) &
                  o.status.equals('PAID'),
            ))
            .get();

    return orders.fold<int>(0, (sum, order) => sum + order.grandTotal);
  }

  Future<List<SalesChartPoint>> getSalesChart({
    required DashboardFilter filter,
    required DateTime start,
    required DateTime end,
  }) async {
    switch (filter) {
      case DashboardFilter.daily:
        return _dailyChart();

      case DashboardFilter.weekly:
        return _weeklyChart();

      case DashboardFilter.monthly:
        return _monthlyChart();

      case DashboardFilter.yearly:
        return _yearlyChart();

      case DashboardFilter.custom:
        return _customRangeChart(start: start, end: end);
    }
  }

  Future<List<SalesChartPoint>> _dailyChart() async {
    final now = DateTime.now();

    final result = <SalesChartPoint>[];

    for (int h = 0; h < 24; h++) {
      final start = DateTime(now.year, now.month, now.day, h);

      final end = start.add(const Duration(hours: 1));

      final total = await _salesBetween(start, end);

      result.add(SalesChartPoint(label: '$h', value: total.toDouble()));
    }

    return result;
  }

  Future<List<SalesChartPoint>> _weeklyChart() async {
    final now = DateTime.now();

    final result = <SalesChartPoint>[];

    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));

      final start = DateTime(day.year, day.month, day.day);

      final end = start.add(const Duration(days: 1));

      final total = await _salesBetween(start, end);

      result.add(
        SalesChartPoint(
          label: '${day.day}/${day.month}',
          value: total.toDouble(),
        ),
      );
    }

    return result;
  }

  Future<List<SalesChartPoint>> _monthlyChart() async {
    final now = DateTime.now();

    final result = <SalesChartPoint>[];

    for (int i = 29; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));

      final start = DateTime(day.year, day.month, day.day);

      final end = start.add(const Duration(days: 1));

      final total = await _salesBetween(start, end);

      result.add(SalesChartPoint(label: '${day.day}', value: total.toDouble()));
    }

    return result;
  }

  Future<List<SalesChartPoint>> _yearlyChart() async {
    final now = DateTime.now();

    final result = <SalesChartPoint>[];

    for (int month = 1; month <= 12; month++) {
      final start = DateTime(now.year, month, 1);

      final end = month == 12
          ? DateTime(now.year + 1, 1, 1)
          : DateTime(now.year, month + 1, 1);

      final total = await _salesBetween(start, end);

      result.add(
        SalesChartPoint(label: _monthName(month), value: total.toDouble()),
      );
    }

    return result;
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return months[month - 1];
  }

  Future<List<SalesChartPoint>> _customRangeChart({
    required DateTime start,
    required DateTime end,
  }) async {
    final orders =
        await (db.select(db.orders)..where(
              (tbl) =>
                  tbl.createdAt.isBiggerOrEqualValue(start) &
                  tbl.createdAt.isSmallerOrEqualValue(end),
            ))
            .get();

    final Map<String, int> grouped = {};

    for (final order in orders) {
      final key = DateFormat('dd/MM').format(order.createdAt);

      grouped.update(
        key,
        (value) => value + order.grandTotal,
        ifAbsent: () => order.grandTotal,
      );
    }

    return grouped.entries.map((e) {
      return SalesChartPoint(label: e.key, value: e.value.toDouble());
    }).toList();
  }

  Future<double> getTotalSales(DateTime start, DateTime end) async {
    final result =
        await (db.select(db.orders)..where(
              (o) =>
                  o.createdAt.isBiggerOrEqualValue(start) &
                  o.createdAt.isSmallerOrEqualValue(end),
            ))
            .get();

    return result.fold<double>(0, (sum, item) => sum + item.grandTotal);
  }

  Future<List<PaymentSummary>> getPaymentSummary({
    required DateTime start,
    required DateTime end,
  }) async {
    final query = db.select(db.payments).join([
      innerJoin(
        db.paymentMethods,
        db.paymentMethods.id.equalsExp(db.payments.paymentMethodId),
      ),
      innerJoin(db.orders, db.orders.id.equalsExp(db.payments.orderId)),
    ]);

    query.where(
      db.payments.paidAt.isBiggerOrEqualValue(start) &
          db.payments.paidAt.isSmallerOrEqualValue(end) &
          db.orders.status.equals('PAID'),
    );

    final rows = await query.get();

    final Map<int, PaymentSummary> grouped = {};

    for (final row in rows) {
      final payment = row.readTable(db.payments);
      final method = row.readTable(db.paymentMethods);

      if (grouped.containsKey(method.id)) {
        final existing = grouped[method.id]!;

        grouped[method.id] = PaymentSummary(
          paymentMethodId: existing.paymentMethodId,
          paymentMethodName: existing.paymentMethodName,
          totalAmount: existing.totalAmount + payment.amount,
          totalTransactions: existing.totalTransactions + 1,
        );
      } else {
        grouped[method.id] = PaymentSummary(
          paymentMethodId: method.id,
          paymentMethodName: method.name,
          totalAmount: payment.amount,
          totalTransactions: 1,
        );
      }
    }

    return grouped.values.toList()
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
  }

  // Future<List<TopProduct>> getTopProducts1(DateTime start, DateTime end) async {
  //   final result = await db
  //       .customSelect(
  //         '''
  //   SELECT
  //     p.name,
  //     SUM(oi.quantity) AS qty,
  //     SUM(oi.subTotal) AS revenue
  //   FROM orderItems oi
  //   INNER JOIN products p
  //     ON p.id = oi.productId
  //   INNER JOIN orders o
  //     ON o.id = oi.orderId
  //   WHERE o.createdAt BETWEEN ? AND ?
  //   GROUP BY p.id, p.name
  //   ORDER BY qty DESC
  //   LIMIT 5
  //   ''',
  //         variables: [Variable<DateTime>(start), Variable<DateTime>(end)],
  //         readsFrom: {db.products, db.orderItems, db.orders},
  //       )
  //       .get();

  //   return result.map((row) {
  //     return TopProduct(
  //       name: row.read<String>('name'),
  //       revenue: row.read<int>('revenue'),
  //       productId: row.read<int>('productId'),
  //       quantity: row.read<int>('quantity'),
  //     );
  //   }).toList();
  // }

  // Future<DashboardStats> getStatistics1(DateTime start, DateTime end) async {
  //   final ordersResult =
  //       await (db.select(db.orders)..where(
  //             (o) =>
  //                 o.createdAt.isBiggerOrEqualValue(start) &
  //                 o.createdAt.isSmallerOrEqualValue(end),
  //           ))
  //           .get();

  //   final orderIds = ordersResult.map((e) => e.id).toList();

  //   int totalItems = 0;

  //   if (orderIds.isNotEmpty) {
  //     final items = await (db.select(
  //       db.orderItems,
  //     )..where((i) => i.orderId.isIn(orderIds))).get();

  //     totalItems = items.fold(0, (sum, item) => sum + item.quantity);
  //   }

  //   final totalSales = ordersResult.fold<double>(
  //     0,
  //     (sum, order) => sum + order.grandTotal,
  //   );

  //   final totalOrders = ordersResult.length;

  //   final averageOrder = totalOrders == 0 ? 0 : totalSales / totalOrders;

  //   return DashboardStats(
  //     totalSales: totalSales.toInt(),
  //     totalOrders: totalOrders,
  //     averageOrder: averageOrder.toInt(),
  //     totalItems: totalItems,
  //   );
  // }
}
