class TopSellingItem {
  final String foodName;
  final int quantitySold;
  final double revenue;
  final double percentage;

  TopSellingItem({
    required this.foodName,
    required this.quantitySold,
    required this.revenue,
    required this.percentage,
  });

  factory TopSellingItem.fromJson(Map<String, dynamic> json) {
    return TopSellingItem(
      foodName: json['foodName'] as String,
      quantitySold: (json['quantitySold'] is int)
          ? json['quantitySold']
          : int.parse(json['quantitySold'].toString()),
      revenue: (json['revenue'] is num)
          ? (json['revenue'] as num).toDouble()
          : double.parse(json['revenue'].toString()),
      percentage: (json['percentage'] is num)
          ? (json['percentage'] as num).toDouble()
          : double.parse(json['percentage'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'foodName': foodName,
    'quantitySold': quantitySold,
    'revenue': revenue,
    'percentage': percentage,
  };
}

class TopSellingResponse {
  final double totalRevenue;
  final List<TopSellingItem> items;

  TopSellingResponse({
    required this.totalRevenue,
    required this.items,
  });

  factory TopSellingResponse.fromJson(Map<String, dynamic> json) {
    return TopSellingResponse(
      totalRevenue: (json['totalRevenue'] is num)
          ? (json['totalRevenue'] as num).toDouble()
          : double.parse(json['totalRevenue'].toString()),
      items: (json['items'] as List<dynamic>)
          .map((item) => TopSellingItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'totalRevenue': totalRevenue,
    'items': items.map((item) => item.toJson()).toList(),
  };
}