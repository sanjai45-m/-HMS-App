class MonthlyRevenueModel {
  final int month;
  final double revenue;

  MonthlyRevenueModel({
    required this.month,
    required this.revenue,
  });

  factory MonthlyRevenueModel.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueModel(
      month: (json['month'] is int) ? json['month'] : int.parse(json['month'].toString()),
      revenue: (json['revenue'] is num) ? (json['revenue'] as num).toDouble() : double.parse(json['revenue'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'revenue': revenue,
  };
}
