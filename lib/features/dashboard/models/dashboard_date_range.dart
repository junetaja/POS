class DashboardDateRange {
  final DateTime start;
  final DateTime end;

  const DashboardDateRange({required this.start, required this.end});

  DashboardDateRange copyWith({DateTime? start, DateTime? end}) {
    return DashboardDateRange(start: start ?? this.start, end: end ?? this.end);
  }
}
