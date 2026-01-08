/// Dashboard Stats Entity
/// Model for dashboard data
library;

class DashboardStats {
  final int totalProducts;
  final int totalCategories;
  final int lowStockCount;
  final double totalStockValue;
  final TodayStats today;
  final Map<String, WeeklyData> weeklyData;
  final List<StockLogSummary> recentLogs;

  const DashboardStats({
    required this.totalProducts,
    required this.totalCategories,
    required this.lowStockCount,
    required this.totalStockValue,
    required this.today,
    required this.weeklyData,
    required this.recentLogs,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final weeklyMap = <String, WeeklyData>{};
    final weeklyRaw = json['weekly_data'] as Map<String, dynamic>? ?? {};
    weeklyRaw.forEach((key, value) {
      weeklyMap[key] = WeeklyData.fromJson(value);
    });

    final logsRaw = json['recent_logs'] as List? ?? [];
    final logs = logsRaw.map((log) => StockLogSummary.fromJson(log)).toList();

    return DashboardStats(
      totalProducts: json['total_products'] as int? ?? 0,
      totalCategories: json['total_categories'] as int? ?? 0,
      lowStockCount: json['low_stock_count'] as int? ?? 0,
      totalStockValue: (json['total_stock_value'] as num?)?.toDouble() ?? 0.0,
      today: TodayStats.fromJson(json['today'] ?? {}),
      weeklyData: weeklyMap,
      recentLogs: logs,
    );
  }
}

class TodayStats {
  final int inQuantity;
  final int outQuantity;

  const TodayStats({required this.inQuantity, required this.outQuantity});

  factory TodayStats.fromJson(Map<String, dynamic> json) {
    return TodayStats(
      inQuantity: json['in'] as int? ?? 0,
      outQuantity: json['out'] as int? ?? 0,
    );
  }
}

class WeeklyData {
  final int inQuantity;
  final int outQuantity;

  const WeeklyData({required this.inQuantity, required this.outQuantity});

  factory WeeklyData.fromJson(Map<String, dynamic> json) {
    return WeeklyData(
      inQuantity: json['in'] as int? ?? 0,
      outQuantity: json['out'] as int? ?? 0,
    );
  }
}

class StockLogSummary {
  final int id;
  final String productName;
  final String action;
  final String actionDisplay;
  final int quantity;
  final DateTime timestamp;
  final String? userName;

  const StockLogSummary({
    required this.id,
    required this.productName,
    required this.action,
    required this.actionDisplay,
    required this.quantity,
    required this.timestamp,
    this.userName,
  });

  factory StockLogSummary.fromJson(Map<String, dynamic> json) {
    return StockLogSummary(
      id: json['id'] as int,
      productName: json['product_name'] as String? ?? '',
      action: json['action'] as String,
      actionDisplay: json['action_display'] as String? ?? json['action'],
      quantity: json['quantity'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      userName: json['user_name'] as String?,
    );
  }
}
