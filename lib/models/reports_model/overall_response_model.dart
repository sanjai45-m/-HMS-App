class RevenueOverview {
  final int totalBill;
  final double totalRevenue;
  final double totalTax;
  final double totalRoomRevenue;
  final double totalOrderRevenue;
  final double otherRevenue;

  RevenueOverview({
    required this.totalBill,
    required this.totalRevenue,
    required this.totalTax,
    required this.totalRoomRevenue,
    required this.totalOrderRevenue,
    required this.otherRevenue,
  });

  factory RevenueOverview.fromJson(Map<String, dynamic> json) {
    return RevenueOverview(
      totalBill: json['totalBill'],
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalTax: (json['totalTax'] as num).toDouble(),
      totalRoomRevenue: (json['totalRoomRevenue'] as num).toDouble(),
      totalOrderRevenue: (json['totalOrderRevenue'] as num).toDouble(),
      otherRevenue: (json['otherRevenue'] as num).toDouble(),
    );
  }
}
