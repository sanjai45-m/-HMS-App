// payroll/updaterate/update_rate_model.dart

class UpdateRateResponse {
  final int roomTypeId;
  final String roomTypeName;
  final int branchId;
  final String branchName;
  final double defaultprice;
  final List<RateModified> rateModified;

  UpdateRateResponse({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.branchId,
    required this.branchName,
    required this.defaultprice,
    required this.rateModified,
  });

  factory UpdateRateResponse.fromJson(Map<String, dynamic> json) {
    return UpdateRateResponse(
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      defaultprice: (json['defaultprice'] ?? 0.0).toDouble(),
      rateModified:
          (json['rateModified'] as List<dynamic>?)
              ?.map((e) => RateModified.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class RateModified {
  final int roomTypeId;
  final String roomTypeName;
  final int branchId;
  final String branchName;
  final double price;
  final DateTime date;
  final List<DiscountDetail> discountDetails;

  RateModified({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.branchId,
    required this.branchName,
    required this.price,
    required this.date,
    required this.discountDetails,
  });

  factory RateModified.fromJson(Map<String, dynamic> json) {
    return RateModified(
      roomTypeId: json['roomTypeId'] ?? 0,
      roomTypeName: json['roomTypeName'] ?? '',
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      date: DateTime.parse(json['date'] ?? DateTime.now().toString()),
      discountDetails:
          (json['discountDetails'] as List<dynamic>?)
              ?.map((e) => DiscountDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class DiscountDetail {
  final double discountPercentage;
  final double basePrice;
  final double discountAmount;
  final double discountedPrice;

  DiscountDetail({
    required this.discountPercentage,
    required this.basePrice,
    required this.discountAmount,
    required this.discountedPrice,
  });

  factory DiscountDetail.fromJson(Map<String, dynamic> json) {
    return DiscountDetail(
      discountPercentage: (json['discountPercentage'] ?? 0.0).toDouble(),
      basePrice: (json['basePrice'] ?? 0.0).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0.0).toDouble(),
      discountedPrice: (json['discountedPrice'] ?? 0.0).toDouble(),
    );
  }
}
