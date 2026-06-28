import 'package:pos/core/database/repositories/dashboard_payment_summary.dart';
import 'package:pos/core/database/repositories/dashboard_stats_model.dart';
import 'package:pos/core/database/repositories/dashboard_top_product_model.dart';

class TransactionReportModel {
  final DateTime startDate;
  final DateTime endDate;
  final List<PaymentSummary> paymentSummary;
  final List<TopProduct> products;
  final DashboardStats dashboardStats;

  TransactionReportModel({
    required this.startDate,
    required this.endDate,
    required this.paymentSummary,
    required this.products,
    required this.dashboardStats,
  });
}
