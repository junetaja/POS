import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:pos/core/database/repositories/dashboard_sales_chart.dart';

class SalesChartWidget extends StatelessWidget {
  final List<SalesChartPoint> points;

  const SalesChartWidget({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: points
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.value))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
