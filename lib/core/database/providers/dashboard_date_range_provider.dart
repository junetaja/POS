import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/dashboard_provider.dart';
import 'package:pos/core/database/repositories/dashborad_date_range_model.dart';

final dashboardRangeProvider = Provider<DashboardDateRange>((ref) {
  final filter = ref.watch(dashboardFilterProvider);
  final customRange = ref.watch(customRangeProvider);

  return DashboardDateHelper.getRange(filter, customRange: customRange);
});
