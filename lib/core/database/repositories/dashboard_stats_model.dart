class DashboardStats {
  final int totalSales;
  final int totalOrdersPaid;
  final int totalOrdersCancelled;
  final int totalItems;
  final int averageOrder;

  const DashboardStats({
    required this.totalSales,
    required this.totalOrdersPaid,
    required this.totalOrdersCancelled,
    required this.totalItems,
    required this.averageOrder,
  });
}
