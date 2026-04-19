class RoomRevenueResponse {
  final RoomDetails roomDetails;
  final Pagination pagination;

  RoomRevenueResponse({
    required this.roomDetails,
    required this.pagination,
  });

  factory RoomRevenueResponse.fromJson(Map<String, dynamic> json) {
    return RoomRevenueResponse(
      roomDetails: RoomDetails.fromJson(json['roomDetails']),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class RoomDetails {
  final double totalRoomRevenue;
  final int totalBill;
  final List<RoomRevenueDetail> roomRevenueDetails;

  RoomDetails({
    required this.totalRoomRevenue,
    required this.totalBill,
    required this.roomRevenueDetails,
  });

  factory RoomDetails.fromJson(Map<String, dynamic> json) {
    return RoomDetails(
      totalRoomRevenue: (json['totalRoomRevenue'] as num).toDouble(),
      totalBill: json['totalBill'],
      roomRevenueDetails: (json['roomRevenueDetails'] as List)
          .map((e) => RoomRevenueDetail.fromJson(e))
          .toList(),
    );
  }
}
class RoomRevenueDetail {
  final int bookingRoomMapId;
  final int roomId;
  final String roomNo;
  final int roomTypeId;
  final String roomType;
  final double revenue;
  final String guestName;
  final String bookingCode;
  final String status;

  RoomRevenueDetail({
    required this.bookingRoomMapId,
    required this.roomId,
    required this.roomNo,
    required this.roomTypeId,
    required this.roomType,
    required this.revenue,
    required this.guestName,
    required this.bookingCode,
    required this.status,
  });

  factory RoomRevenueDetail.fromJson(Map<String, dynamic> json) {
    return RoomRevenueDetail(
      bookingRoomMapId: json['bookingRoomMapId'],
      roomId: json['roomId'],
      roomNo: json['roomNo'],
      roomTypeId: json['roomTypeId'],
      roomType: json['roomType'],
      revenue: (json['revenue'] as num).toDouble(),
      guestName: json['guestName'],
      bookingCode: json['bookingCode'],
      status: json['status'],
    );
  }
}
class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
  }
}
