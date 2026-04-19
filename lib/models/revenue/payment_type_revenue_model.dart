class PaymentTypeRevenueResponse {
  final double total;
  final List<PaymentTypeRevenueModel> items;

  PaymentTypeRevenueResponse({
    required this.total,
    required this.items,
  });

  factory PaymentTypeRevenueResponse.fromJson(Map<String, dynamic> json) {
    return PaymentTypeRevenueResponse(
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      items: (json['items'] as List<dynamic>?)
          ?.map((item) =>
          PaymentTypeRevenueModel.fromJson(item as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class PaymentTypeRevenueModel {
  final String paymentType;
  final double revenue;
  final double percentage;

  PaymentTypeRevenueModel({
    required this.paymentType,
    required this.revenue,
    required this.percentage,
  });

  factory PaymentTypeRevenueModel.fromJson(Map<String, dynamic> json) {
    return PaymentTypeRevenueModel(
      paymentType: json['paymentType'] ?? 'Unknown',
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentType': paymentType,
      'revenue': revenue,
      'percentage': percentage,
    };
  }
}