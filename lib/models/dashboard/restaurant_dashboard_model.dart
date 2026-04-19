class RestaurantOverviewModel {
  final Details details;

  RestaurantOverviewModel({required this.details});

  factory RestaurantOverviewModel.fromJson(Map<String, dynamic> json) {
    return RestaurantOverviewModel(
      details: Details.fromJson(json['details'] ?? {}),
    );
  }
}

class Details {
  final RestaurantOverview restaurantOverview;

  Details({required this.restaurantOverview});

  factory Details.fromJson(Map<String, dynamic> json) {
    return Details(
      restaurantOverview:
      RestaurantOverview.fromJson(json['restaurantOverView'] ?? {}),
    );
  }
}

class RestaurantOverview {
  final int totalOrderToday;
  final int todaysTotalKitchen;
  final int todaysTotalBilling;
  final int pendingGuestPayments;
  final int vendorPending;
  final int unPaidBills;
  final int vendorBillsDue;
  final int pendingOrders;
  final int pendingOrdersKitchen;
  final int pendingOrdersBillings;
  final double avgPrepTime;
  final String? fastestItem;
  final double fastestItemPrepTime;

  final List<RevenueByCategory> revenueByCategory;
  final List<LowStockAlert> lowStockAlerts;
  final OrderBillingBreakdown orderBillingBreakdown;
  final List<LiveOrderQueue> liveOrderQueue;

  RestaurantOverview({
    required this.totalOrderToday,
    required this.todaysTotalKitchen,
    required this.todaysTotalBilling,
    required this.pendingGuestPayments,
    required this.vendorPending,
    required this.unPaidBills,
    required this.vendorBillsDue,
    required this.pendingOrders,
    required this.pendingOrdersKitchen,
    required this.pendingOrdersBillings,
    required this.avgPrepTime,
    this.fastestItem,
    required this.fastestItemPrepTime,
    required this.revenueByCategory,
    required this.lowStockAlerts,
    required this.orderBillingBreakdown,
    required this.liveOrderQueue,
  });

  factory RestaurantOverview.fromJson(Map<String, dynamic> json) {
    return RestaurantOverview(
      totalOrderToday: json['totalOrderToday'] ?? 0,
      todaysTotalKitchen: json['todaysTotalKitchen'] ?? 0,
      todaysTotalBilling: json['todaysTotalBilling'] ?? 0,
      pendingGuestPayments: json['pendingGuestPayments'] ?? 0,
      vendorPending: json['vendorPending'] ?? 0,
      unPaidBills: json['unPaidBills'] ?? 0,
      vendorBillsDue: json['vendorBillsDue'] ?? 0,
      pendingOrders: json['pendingOrders'] ?? 0,
      pendingOrdersKitchen: json['pendingOrdersKitchen'] ?? 0,
      pendingOrdersBillings: json['pendingOrdersBillings'] ?? 0,
      avgPrepTime: (json['avgPrepTime'] ?? 0).toDouble(),
      fastestItem: json['fastestItem'],
      fastestItemPrepTime: (json['fastestItemPrepTime'] ?? 0).toDouble(),
      revenueByCategory: (json['revenueByCategory'] as List? ?? [])
          .map((e) => RevenueByCategory.fromJson(e))
          .toList(),
      lowStockAlerts: (json['lowStockAlerts'] as List? ?? [])
          .map((e) => LowStockAlert.fromJson(e))
          .toList(),
      orderBillingBreakdown:
      OrderBillingBreakdown.fromJson(json['orderBillingBreakdown'] ?? {}),
      liveOrderQueue: (json['liveOrderQueue'] as List? ?? [])
          .map((e) => LiveOrderQueue.fromJson(e))
          .toList(),
    );
  }
}

class RevenueByCategory {
  final int categoryId;
  final String categoryName;
  final double revenue;

  RevenueByCategory({
    required this.categoryId,
    required this.categoryName,
    required this.revenue,
  });

  factory RevenueByCategory.fromJson(Map<String, dynamic> json) {
    return RevenueByCategory(
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      revenue: (json['revenue'] ?? 0).toDouble(),
    );
  }
}

class LowStockAlert {
  final int itemId;
  final String itemName;
  final String? itemImage;
  final int minimumStockLevel;
  final double currentStockKg;
  final String lastPurchasedDate;

  LowStockAlert({
    required this.itemId,
    required this.itemName,
    required this.itemImage,
    required this.minimumStockLevel,
    required this.currentStockKg,
    required this.lastPurchasedDate,
  });

  factory LowStockAlert.fromJson(Map<String, dynamic> json) {
    return LowStockAlert(
      itemId: json['itemId'] ?? 0,
      itemName: json['itemName'] ?? '',
      itemImage: json['itemImage'],
      minimumStockLevel: json['minimumStockLevel'] ?? 0,
      currentStockKg: (json['currentStockKg'] ?? 0).toDouble(),
      lastPurchasedDate: json['lastPurchasedDate'] ?? '',
    );
  }
}

class OrderBillingBreakdown {
  final double cashAmount;
  final double postToBillAmount;
  final double total;
  final double cashPercentage;
  final double postToBillPercentage;

  OrderBillingBreakdown({
    required this.cashAmount,
    required this.postToBillAmount,
    required this.total,
    required this.cashPercentage,
    required this.postToBillPercentage,
  });

  factory OrderBillingBreakdown.fromJson(Map<String, dynamic> json) {
    return OrderBillingBreakdown(
      cashAmount: (json['cashAmount'] ?? 0).toDouble(),
      postToBillAmount: (json['postToBillAmount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      cashPercentage: (json['cashPercentage'] ?? 0).toDouble(),
      postToBillPercentage: (json['postToBillPercentage'] ?? 0).toDouble(),
    );
  }
}

class LiveOrderQueue {
  final int orderId;
  final String roomNo;
  final String orderNo;
  final double totalAmount;
  final String createdDate;
  final int itemCount;
  final List<FoodDetail> foodDetails;

  LiveOrderQueue({
    required this.orderId,
    required this.roomNo,
    required this.orderNo,
    required this.totalAmount,
    required this.createdDate,
    required this.itemCount,
    required this.foodDetails,
  });

  factory LiveOrderQueue.fromJson(Map<String, dynamic> json) {
    return LiveOrderQueue(
      orderId: json['orderId'] ?? 0,
      roomNo: json['roomNo'] ?? '',
      orderNo: json['orderNo'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      createdDate: json['createdDate'] ?? '',
      itemCount: json['itemCount'] ?? 0,
      foodDetails: (json['foodDetails'] as List? ?? [])
          .map((e) => FoodDetail.fromJson(e))
          .toList(),
    );
  }
}

class FoodDetail {
  final String foodName;
  final bool isVeg;

  FoodDetail({
    required this.foodName,
    required this.isVeg,
  });

  factory FoodDetail.fromJson(Map<String, dynamic> json) {
    return FoodDetail(
      foodName: json['foodName'] ?? '',
      isVeg: json['isVeg'] ?? false,
    );
  }
}
