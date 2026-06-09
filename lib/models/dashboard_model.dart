class DashboardTotals {
  final double revenue;
  final double cost;
  final double profit;
  final int orders;
  final int customers;

  DashboardTotals({
    required this.revenue,
    required this.cost,
    required this.profit,
    required this.orders,
    required this.customers,
  });

  factory DashboardTotals.fromJson(Map<String, dynamic> json) {
    return DashboardTotals(
      revenue: double.tryParse(json['revenue']?.toString() ?? '0') ?? 0.0,
      cost: double.tryParse(json['cost']?.toString() ?? '0') ?? 0.0,
      profit: double.tryParse(json['profit']?.toString() ?? '0') ?? 0.0,
      orders: int.tryParse(json['orders']?.toString() ?? '0') ?? 0,
      customers: int.tryParse(json['customers']?.toString() ?? '0') ?? 0,
    );
  }
}

class DashboardChartItem {
  final String date;
  final double revenue;
  final double cost;
  final double profit;

  DashboardChartItem({
    required this.date,
    required this.revenue,
    required this.cost,
    required this.profit,
  });

  factory DashboardChartItem.fromJson(Map<String, dynamic> json) {
    return DashboardChartItem(
      date: json['date'] ?? '',
      revenue: double.tryParse(json['revenue']?.toString() ?? '0') ?? 0.0,
      cost: double.tryParse(json['cost']?.toString() ?? '0') ?? 0.0,
      profit: double.tryParse(json['profit']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class TopProductItem {
  final String name;
  final int sold;
  final double revenue;

  TopProductItem({
    required this.name,
    required this.sold,
    required this.revenue,
  });

  factory TopProductItem.fromJson(Map<String, dynamic> json) {
    return TopProductItem(
      name: json['name'] ?? '',
      sold: int.tryParse(json['sold']?.toString() ?? '0') ?? 0,
      revenue: double.tryParse(json['revenue']?.toString() ?? '0') ?? 0.0,
    );
  }
}

class LowStockItem {
  final String name;
  final int remaining;

  LowStockItem({
    required this.name,
    required this.remaining,
  });

  factory LowStockItem.fromJson(Map<String, dynamic> json) {
    return LowStockItem(
      name: json['name'] ?? '',
      remaining: int.tryParse(json['remaining']?.toString() ?? '0') ?? 0,
    );
  }
}

class DashboardModel {
  final DashboardTotals totals;
  final List<DashboardChartItem> chartData;
  final List<TopProductItem> topProducts;
  final List<LowStockItem> lowStock;

  DashboardModel({
    required this.totals,
    required this.chartData,
    required this.topProducts,
    required this.lowStock,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    var chartList = json['chartData'] as List? ?? [];
    var topList = json['topProducts'] as List? ?? [];
    var lowList = json['lowStock'] as List? ?? [];

    return DashboardModel(
      totals: DashboardTotals.fromJson(json['totals'] ?? {}),
      chartData: chartList.map((e) => DashboardChartItem.fromJson(e)).toList(),
      topProducts: topList.map((e) => TopProductItem.fromJson(e)).toList(),
      lowStock: lowList.map((e) => LowStockItem.fromJson(e)).toList(),
    );
  }
}
