import '../../models/branch/branch_list_response_model.dart';

class FoodRevenueReportResponse {
  final FoodRevenueReport report;
  final Pagination pagination;

  FoodRevenueReportResponse({
    required this.report,
    required this.pagination,
  });

  factory FoodRevenueReportResponse.fromJson(Map<String, dynamic> json) {
    return FoodRevenueReportResponse(
      report: FoodRevenueReport.fromJson(json['foodRevenueReport']),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}


class FoodRevenueReport {
  final double revenue;
  final int billCount;
  final List<FoodRevenueDetail> foodRevenueDetails;

  FoodRevenueReport({
    required this.revenue,
    required this.billCount,
    required this.foodRevenueDetails,
  });

  factory FoodRevenueReport.fromJson(Map<String, dynamic> json) {
    return FoodRevenueReport(
      revenue: (json['revenue'] as num).toDouble(),
      billCount: json['billCount'],
      foodRevenueDetails: (json['foodRevenueDetails'] as List)
          .map((e) => FoodRevenueDetail.fromJson(e))
          .toList(),
    );
  }
}


class FoodRevenueDetail {
  final int orderId;
  final DateTime orderDate;
  final String orderCode;
  final int bookingRoomMapId;
  final String roomName;
  final String roomNo;
  final String customerName;
  final double price;

  FoodRevenueDetail({
    required this.orderId,
    required this.orderDate,
    required this.orderCode,
    required this.bookingRoomMapId,
    required this.roomName,
    required this.roomNo,
    required this.customerName,
    required this.price,
  });

  factory FoodRevenueDetail.fromJson(Map<String, dynamic> json) {
    return FoodRevenueDetail(
      orderId: json['orderId'],
      orderDate: DateTime.parse(json['orderDate']),
      orderCode: json['orderCode'],
      bookingRoomMapId: json['bookingRoomMapId'],
      roomName: json['roomName'],
      roomNo: json['roomNo'],
      customerName: json['customerName'],
      price: (json['price'] as num).toDouble(),
    );
  }
}
