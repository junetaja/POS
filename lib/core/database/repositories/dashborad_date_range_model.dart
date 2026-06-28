import 'package:pos/core/database/providers/dashboard_provider.dart';

class DashboardDateRange {
  final DateTime start;
  final DateTime end;

  DashboardDateRange({required this.start, required this.end});
}

class DashboardDateHelper {
  static DashboardDateRange getRange(
    DashboardFilter filter, {
    DashboardDateRange? customRange,
  }) {
    final now = DateTime.now();

    switch (filter) {
      case DashboardFilter.custom:
        return customRange!;

      case DashboardFilter.daily:
        return DashboardDateRange(
          start: DateTime(now.year, now.month, now.day),
          end: now,
        );

      case DashboardFilter.weekly:
        final start = now.subtract(Duration(days: now.weekday - 1));

        return DashboardDateRange(
          start: DateTime(start.year, start.month, start.day),
          end: now,
        );

      case DashboardFilter.monthly:
        return DashboardDateRange(
          start: DateTime(now.year, now.month, 1),
          end: now,
        );

      case DashboardFilter.yearly:
        return DashboardDateRange(start: DateTime(now.year, 1, 1), end: now);
    }
  }
}

// class DashboardDateHelper {
//   static DashboardDateRange getRange(DashboardFilter filter) {
//     final now = DateTime.now();

//     switch (filter) {
//       case DashboardFilter.daily:
//         return DashboardDateRange(
//           start: DateTime(now.year, now.month, now.day),
//           end: now,
//         );

//       case DashboardFilter.weekly:
//         return DashboardDateRange(
//           start: now.subtract(const Duration(days: 7)),
//           end: now,
//         );

//       case DashboardFilter.monthly:
//         return DashboardDateRange(
//           start: DateTime(now.year, now.month, 1),
//           end: now,
//         );

//       case DashboardFilter.yearly:
//         return DashboardDateRange(start: DateTime(now.year, 1, 1), end: now);
//     }
//   }
// }
