import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/dashboard_date_range_provider.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/dashboard_payment_summary.dart';
import 'package:pos/core/database/repositories/dashboard_repository.dart';
import 'package:pos/core/database/repositories/dashboard_sales_chart.dart';
import 'package:pos/core/database/repositories/dashboard_stats_model.dart';
import 'package:pos/core/database/repositories/dashboard_top_product_model.dart';
import 'package:pos/core/database/repositories/dashborad_date_range_model.dart';

// enum DashboardFilter { daily, weekly, monthly, yearly }

enum DashboardFilter { daily, weekly, monthly, yearly, custom }

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.read(databaseProvider));
});

final dashboardFilterProvider = StateProvider<DashboardFilter>(
  (ref) => DashboardFilter.daily,
);

final statisticsProvider = FutureProvider((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);

  final range = ref.watch(dashboardRangeProvider);

  return repo.getStatistics(start: range.start, end: range.end);
});

final topProductsProvider = FutureProvider<List<TopProduct>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);

  final range = ref.watch(dashboardRangeProvider);

  return repo.getTopProducts(start: range.start, end: range.end);
});

final salesChartProvider = FutureProvider<List<SalesChartPoint>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);

  final filter = ref.watch(dashboardFilterProvider);

  final range = ref.watch(dashboardRangeProvider);

  return repo.getSalesChart(filter: filter, start: range.start, end: range.end);
});

final paymentSummaryProvider = FutureProvider<List<PaymentSummary>>((
  ref,
) async {
  final repo = ref.watch(dashboardRepositoryProvider);

  final filter = ref.watch(dashboardFilterProvider);

  final customRange = ref.watch(customRangeProvider);

  final range = DashboardDateHelper.getRange(filter, customRange: customRange);

  return repo.getPaymentSummary(start: range.start, end: range.end);
});

final dashboardProvider = FutureProvider<DashboardStats>((ref) async {
  final filter = ref.watch(dashboardFilterProvider);

  final repo = ref.watch(dashboardRepositoryProvider);

  final now = DateTime.now();

  DateTime start;
  DateTime end = now;

  switch (filter) {
    case DashboardFilter.daily:
      start = DateTime(now.year, now.month, now.day);
      break;

    case DashboardFilter.weekly:
      start = now.subtract(const Duration(days: 7));
      break;

    case DashboardFilter.monthly:
      start = DateTime(now.year, now.month);
      break;

    case DashboardFilter.yearly:
      start = DateTime(now.year);
      break;

    case DashboardFilter.custom:
      // TODO: Handle this case.
      throw UnimplementedError();
  }

  return repo.getStatistics(start: start, end: end);
});

final customRangeProvider = StateProvider<DashboardDateRange>((ref) {
  final now = DateTime.now();

  return DashboardDateRange(
    start: DateTime(now.year, now.month, now.day),
    end: DateTime(now.year, now.month, now.day, 23, 59, 59),
  );
});
