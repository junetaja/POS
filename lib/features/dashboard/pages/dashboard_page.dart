import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/providers/dashboard_date_range_provider.dart';
import 'package:pos/core/database/providers/dashboard_provider.dart';
import 'package:pos/core/database/repositories/dashborad_date_range_model.dart';
import 'package:pos/features/dashboard/pages/dashboard_chart.dart';
import 'package:pos/features/dashboard/pages/dashboard_filter.dart';
import 'package:pos/features/dashboard/pages/dashboard_payment_summary.dart';
import 'package:pos/features/dashboard/pages/dashboard_stats.dart';
import 'package:pos/features/dashboard/pages/dashboard_top_product.dart';
import 'package:pos/features/reports/models/transaction_report_model.dart';
import 'package:pos/features/settings/providers/report_data_provider.dart';

final expandSummary = StateProvider<bool>((ref) => false);
final expandItem = StateProvider<bool>((ref) => false);
final expandTrans = StateProvider<bool>((ref) => false);
final expandChart = StateProvider<bool>((ref) => false);

final paidTransaction = StateProvider<int>((ref) => 0);
final cancelledTransaction = StateProvider<int>((ref) => 0);

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => DashboardPageState();
}

class DashboardPageState extends ConsumerState<DashboardPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(dashboardFilterProvider.notifier).state = DashboardFilter.daily;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topProducts = ref.watch(topProductsProvider);

    final expandPayment = ref.watch(expandSummary);

    final expandItems = ref.watch(expandItem);

    final expandTransaction = ref.watch(expandTrans);

    final expandCharts = ref.watch(expandChart);

    final filter = ref.watch(dashboardFilterProvider);

    Future<void> pullRefresh() async {
      ref.read(dashboardFilterProvider.notifier).state = DashboardFilter.daily;
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: pullRefresh,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const DashboardFilterWidget(),

              const SizedBox(height: 10),

              if (filter == DashboardFilter.custom)
                _buildCustomRange(context, ref),

              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Stats(),

                      const SizedBox(height: 24),

                      expandCharts
                          ? chartWidget(context, ref)
                          : const SizedBox(height: 1),

                      const SizedBox(height: 24),

                      expandPayment
                          ? paymentMethodWidget(context, ref)
                          : const SizedBox(height: 1),

                      const SizedBox(height: 24),

                      expandTransaction
                          ? transactionWidget(context, ref)
                          : const SizedBox(height: 1),

                      const SizedBox(height: 24),

                      expandItems
                          ? topProducts.when(
                              data: (products) {
                                return SizedBox(
                                  height:
                                      400, // Sesuaikan estimasi tinggi list produk terlaris Anda
                                  child: TopProductCard(
                                    products: products,
                                    title: 'TOP PRODUCT',
                                  ),
                                );
                              },
                              loading: () => const Padding(
                                padding: EdgeInsets.all(20.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              error: (e, _) => Text(e.toString()),
                            )
                          : const SizedBox(height: 1),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Stats extends ConsumerWidget {
  const Stats({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statisticsProvider);
    final expandCharts = ref.watch(expandChart);
    final expandTransaction = ref.watch(expandTrans);
    final expandPayment = ref.watch(expandSummary);
    final expandItems = ref.watch(expandItem);
    return stats.when(
      data: (data) {
        return LayoutBuilder(
          builder: (context, constraints) {
            // Menghitung tinggi ideal berdasarkan ratio aspek kartu Anda (1.6)
            final cardWidth = constraints.maxWidth / 4;
            final cardHeight = cardWidth / 0.4;

            return SizedBox(
              height:
                  cardHeight, // Mengunci tinggi agar unbounded constraints hilang
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      ref.read(expandSummary.notifier).state = !expandPayment;
                      if (expandItems) {
                        ref.read(expandItem.notifier).state = false;
                      }
                      if (expandTransaction) {
                        ref.read(expandTrans.notifier).state = false;
                      }
                      if (expandCharts) {
                        ref.read(expandChart.notifier).state = false;
                      }
                    },
                    child: DashboardStatisticCard(
                      title: 'Penjualan',
                      value:
                          'Rp ${NumberFormat.decimalPattern('id').format(data.totalSales)}',
                      icon: Icons.payments,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      ref.read(paidTransaction.notifier).state =
                          data.totalOrdersPaid;
                      ref.read(cancelledTransaction.notifier).state =
                          data.totalOrdersCancelled;
                      ref.read(expandTrans.notifier).state = !expandTransaction;
                      if (expandPayment) {
                        ref.read(expandSummary.notifier).state = false;
                      }
                      if (expandItems) {
                        ref.read(expandItem.notifier).state = false;
                      }
                      if (expandCharts) {
                        ref.read(expandChart.notifier).state = false;
                      }
                    },
                    child: DashboardStatisticCard(
                      title: 'Transaksi',
                      value:
                          '${data.totalOrdersPaid + data.totalOrdersCancelled}',
                      icon: Icons.receipt_long,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      if (data.totalItems == 0) return;
                      ref.read(expandItem.notifier).state = !expandItems;
                      if (expandPayment) {
                        ref.read(expandSummary.notifier).state = false;
                      }
                      if (expandTransaction) {
                        ref.read(expandTrans.notifier).state = false;
                      }
                      if (expandCharts) {
                        ref.read(expandChart.notifier).state = false;
                      }
                    },
                    child: DashboardStatisticCard(
                      title: 'Item Terjual',
                      value: '${data.totalItems}',
                      icon: Icons.shopping_bag,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      ref.read(expandChart.notifier).state = !expandCharts;

                      if (expandPayment) {
                        ref.read(expandSummary.notifier).state = false;
                      }
                      if (expandTransaction) {
                        ref.read(expandTrans.notifier).state = false;
                      }
                      if (expandItems) {
                        ref.read(expandItem.notifier).state = false;
                      }
                    },
                    child: DashboardStatisticCard(
                      title: 'Rata-rata',
                      value:
                          'Rp ${NumberFormat.decimalPattern('id').format(data.averageOrder)}',
                      icon: Icons.bar_chart,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(20.0),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text(e.toString()),
    );
  }
}

Widget _buildCustomRange(BuildContext context, WidgetRef ref) {
  final range = ref.watch(customRangeProvider);

  return Card(
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      tileColor: Colors.white,
      iconColor: const Color(0xFFFF7A00),
      leading: const Icon(Icons.date_range),
      title: Text(
        '${DateFormat("dd MMM yyyy").format(range.start)}'
        ' - '
        '${DateFormat("dd MMM yyyy").format(range.end)}',
      ),
      trailing: const Icon(Icons.edit),
      onTap: () async {
        HapticFeedback.mediumImpact();
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          initialDateRange: DateTimeRange(start: range.start, end: range.end),
        );

        if (picked == null) {
          return;
        }

        ref.read(customRangeProvider.notifier).state = DashboardDateRange(
          start: DateTime(
            picked.start.year,
            picked.start.month,
            picked.start.day,
          ),
          end: DateTime(
            picked.end.year,
            picked.end.month,
            picked.end.day,
            23,
            59,
            59,
          ),
        );
      },
    ),
  );
}

Widget paymentMethodWidget(BuildContext context, WidgetRef ref) {
  final paymentSummary = ref.watch(paymentSummaryProvider);
  var hasData = false;

  int total = 0;
  return Column(
    children: [
      const Text(
        'METHODE PEMBAYARAN',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),

      const SizedBox(height: 12),

      paymentSummary.when(
        loading: () => const CircularProgressIndicator(),

        error: (e, _) => Text(e.toString()),

        data: (items) {
          total = items.fold<int>(0, (sum, item) => sum + item.totalAmount);
          hasData = true;

          if (items.isEmpty) {
            hasData = false;
            return const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada transaksi'),
              ),
            );
          }

          return Column(
            children: items
                .map(
                  (item) => PaymentSummaryCard(
                    title: item.paymentMethodName,
                    amount: item.totalAmount,
                    transactions: item.totalTransactions,
                  ),
                )
                .toList(),
          );
        },
      ),

      Card(
        color: Colors.white,
        child: ListTile(
          title: const Text(
            'TOTAL PENJUALAN',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF7A00),
            ),
          ),
          trailing: Text(
            'Rp ${NumberFormat.decimalPattern('id').format(total)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFF7A00),
            ),
          ),
        ),
      ),

      if (hasData)
        InkWell(
          child: Card(
            // color: Colors.white,
            color: Color(0xFFFF7A00),
            child: ListTile(
              title: const Text(
                'CETAK LAPORAN INI',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  // color: Color(0xFFFF7A00),
                  color: Colors.white,
                ),
              ),
            ),
          ),
          onTap: () async {
            HapticFeedback.heavyImpact();
            final range = ref.watch(dashboardRangeProvider);
            // PAYMENT SUMMARY
            paymentSummary.when(
              data: (items) {
                total = items.fold<int>(
                  0,
                  (sum, item) => sum + item.totalAmount,
                );
                hasData = true;
                // STATISTIC DATA
                final stats = ref.watch(statisticsProvider);
                stats.when(
                  data: (dataStats) {
                    // TOP PRODUCTS
                    final topProducts = ref.watch(topProductsProvider);
                    topProducts.when(
                      data: (products) async {
                        final dataModel = TransactionReportModel(
                          startDate: range.start,
                          endDate: range.end,
                          paymentSummary: items,
                          products: products,
                          dashboardStats: dataStats,
                        );
                        if (products.isNotEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Sedang mencetak, pastikan printer tersambung',
                              ),
                            ),
                          );
                          await ref
                              .read(transactionReportServiceProvider)
                              .printReport(dataModel);
                        }
                      },
                      error: (err, stactTrace) => (),
                      loading: () => (),
                    );
                  },
                  error: (err, stackTrace) => (),
                  loading: () => (),
                );
              },
              error: (err, stackTrace) => (),
              loading: () => (),
            );
          },
        ),
    ],
  );
}

Widget transactionWidget(BuildContext context, WidgetRef ref) {
  final paidTrx = ref.watch(paidTransaction);
  final cancelledTrx = ref.watch(cancelledTransaction);
  return Column(
    children: [
      const Text(
        'TRANSAKSI',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),

      const SizedBox(height: 12),

      Card(
        color: Colors.white,
        child: ListTile(
          title: const Text(
            'TRX SUKSES',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
          ),
          trailing: Text(
            paidTrx.toString(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      Card(
        color: Colors.white,
        child: ListTile(
          title: const Text(
            'TRX BATAL',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
          ),
          trailing: Text(
            cancelledTrx.toString(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    ],
  );
}

Widget chartWidget(BuildContext context, WidgetRef ref) {
  final chart = ref.watch(salesChartProvider);
  return chart.when(
    data: (points) {
      return SizedBox(
        height: 250, // Berikan tinggi pasti untuk area Chart
        child: SalesChartWidget(points: points),
      );
    },
    loading: () => const SizedBox(
      height: 200, // sesuaikan dengan perkiraan tinggi chart Anda
      child: Center(child: CircularProgressIndicator()),
    ),
    error: (e, _) => Text(e.toString()),
  );
}
