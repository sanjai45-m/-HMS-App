class BookingOverviewModel {
  final String source;
  final int bookingCount;
  final int? otaId;
  final int totalRoomCount;
  final double totalBookedAmount;
  final double occupancyPercentage;

  BookingOverviewModel({
    required this.source,
    required this.bookingCount,
    this.otaId,
    required this.totalRoomCount,
    required this.totalBookedAmount,
    this.occupancyPercentage = 0.0,
  });

  factory BookingOverviewModel.fromJson(Map<String, dynamic> json) {
    return BookingOverviewModel(
      source: json['source'] ?? '',
      bookingCount: json['bookingCount'] ?? 0,
      otaId: json['otaId'] ?? 0,
      totalRoomCount: json['totalRoomCount'] ?? 0,
      totalBookedAmount: (json['totalBookedAmount'] as num?)?.toDouble() ?? 0.0,
      occupancyPercentage:
          (json['occupancyPercentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'source': source,
      'bookingCount': bookingCount,
      'otaId': otaId,
      'totalRoomCount': totalRoomCount,
      'totalBookedAmount': totalBookedAmount,
      'occupancyPercentage': occupancyPercentage,
    };
  }
}
