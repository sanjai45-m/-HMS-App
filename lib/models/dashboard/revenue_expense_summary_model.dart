class RevenueExpenseSummaryModel {
  final double dailyActualRevenue;
  final double dailyRevenue;
  final double dailyPending;
  final double monthlyActualRevenue;
  final double monthlyRevenue;
  final double monthlyPending;
  final double dailyExpense;
  final double monthlyExpense;

  final double dailyGst;
  final double monthlyGst;
  final double dailyCommission;
  final double monthlyCommission;
  final double dailyNetRevenue;
  final double monthlyNetRevenue;

  final String? fromDate;
  final String? toDate;

  RevenueExpenseSummaryModel({
    required this.dailyActualRevenue,
    required this.dailyPending,
    required this.monthlyActualRevenue,
    required this.monthlyPending,
    required this.dailyRevenue,
    required this.monthlyRevenue,
    required this.dailyExpense,
    required this.monthlyExpense,
    required this.dailyGst,
    required this.monthlyGst,
    required this.dailyCommission,
    required this.monthlyCommission,
    required this.dailyNetRevenue,
    required this.monthlyNetRevenue,
    this.fromDate,
    this.toDate,
  });

  factory RevenueExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    return RevenueExpenseSummaryModel(
      dailyActualRevenue: (json['dailyActualRevenue'] ?? 0).toDouble(),
      dailyRevenue: (json['dailyRevenue'] ?? 0).toDouble(),
      dailyPending: (json['dailyPending'] ?? 0).toDouble(),
      monthlyActualRevenue: (json['monthlyActualRevenue'] ?? 0).toDouble(),
      monthlyRevenue: (json['monthlyRevenue'] ?? 0).toDouble(),
      monthlyPending: (json['monthlyPending'] ?? 0).toDouble(),
      dailyExpense: (json['dailyExpense'] ?? 0).toDouble(),
      monthlyExpense: (json['monthlyExpense'] ?? 0).toDouble(),
      dailyGst: (json['dailyGst'] ?? 0).toDouble(),
      monthlyGst: (json['monthlyGst'] ?? 0).toDouble(),
      dailyCommission: (json['dailyCommission'] ?? 0).toDouble(),
      monthlyCommission: (json['monthlyCommission'] ?? 0).toDouble(),
      dailyNetRevenue: (json['dailyNetRevenue'] ?? 0).toDouble(),
      monthlyNetRevenue: (json['monthlyNetRevenue'] ?? 0).toDouble(),
      fromDate: json['fromDate'],
      toDate: json['toDate'],
    );
  }
}
