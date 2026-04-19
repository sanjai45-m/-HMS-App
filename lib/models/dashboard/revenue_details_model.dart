// lib/models/dashboard/revenue_details_model.dart
class RevenueDetailsModel {
  final String customerName;
  final int bookingId;
  final int totalNoOfRooms;
  final double grandTotal;
  final double paidAmount;
  final double pendingAmount;
  final String bookingSource;
  final String phoneNumber;
  final String bookingCode;
  final DateTime checkinDate;
  final DateTime checkoutDate;

  RevenueDetailsModel({
    required this.customerName,
    required this.bookingId,
    required this.totalNoOfRooms,
    required this.grandTotal,
    required this.paidAmount,
    required this.pendingAmount,
    required this.bookingSource,
    required this.phoneNumber,
    required this.bookingCode,
    required this.checkinDate,
    required this.checkoutDate,
  });

  factory RevenueDetailsModel.fromJson(Map<String, dynamic> json) {
    return RevenueDetailsModel(
      customerName: json['customerName'] ?? '',
      bookingId: json['bookingId'] ?? 0,
      totalNoOfRooms: json['totalNoOfRooms'] ?? 0,
      grandTotal: (json['grandTotal'] ?? 0.0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0.0).toDouble(),
      pendingAmount: (json['pendingAmount'] ?? 0.0).toDouble(),
      bookingSource: json['bookingSource'] ?? '',
      phoneNumber: (json['phoneNumber'] ?? '').toString(),
      bookingCode: json['bookingCode'] ?? '',
      checkinDate: json['checkinDate'] != null
          ? DateTime.parse(json['checkinDate'])
          : DateTime.now(),
      checkoutDate: json['checkoutDate'] != null
          ? DateTime.parse(json['checkoutDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerName': customerName,
      'bookingId': bookingId,
      'totalNoOfRooms': totalNoOfRooms,
      'grandTotal': grandTotal,
      'paidAmount': paidAmount,
      'pendingAmount': pendingAmount,
      'bookingSource': bookingSource,
      'phoneNumber': phoneNumber,
      'bookingCode': bookingCode,
      'checkinDate': checkinDate.toIso8601String(),
      'checkoutDate': checkoutDate.toIso8601String(),
    };
  }

  String get type {
    if (pendingAmount > 0) return 'Pending';
    if (paidAmount > 0 && pendingAmount <= 0) return 'Collected';
    return 'Revenue';
  }
}
