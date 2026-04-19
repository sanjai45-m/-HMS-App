// payroll/revenue/monthly_revenue_model.dart
class MonthlyRevenueModel {
  final double revenue;
  final double pastRevenue;
  final double revenuePercentage;
  final double expenseAmount;

  MonthlyRevenueModel({
    required this.revenue,
    required this.pastRevenue,
    required this.revenuePercentage,
    required this.expenseAmount,
  });

  factory MonthlyRevenueModel.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueModel(
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      pastRevenue: (json['pastRevenue'] as num?)?.toDouble() ?? 0.0,
      revenuePercentage: (json['revenuePercentage'] as num?)?.toDouble() ?? 0.0,
      expenseAmount: (json['expenseAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'revenue': revenue,
      'pastRevenue': pastRevenue,
      'revenuePercentage': revenuePercentage,
      'expenseAmount': expenseAmount,
    };
  }
}
