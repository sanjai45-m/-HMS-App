// payroll/update_rate/update_rate_model.dart

class UpdateRateRequestModel {
  final int roomTypeId;
  final double price;
  final DateTime date;
  final double discountPercentage;

  UpdateRateRequestModel({
    required this.roomTypeId,
    required this.price,
    required this.date,
    required this.discountPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'price': price,
      'date': date.toIso8601String(),
      'discountPercentage': discountPercentage,
    };
  }

  factory UpdateRateRequestModel.fromJson(Map<String, dynamic> json) {
    return UpdateRateRequestModel(
      roomTypeId: json['roomTypeId'],
      price: json['price']?.toDouble(),
      date: DateTime.parse(json['date']),
      discountPercentage: json['discountPercentage']?.toDouble(),
    );
  }
}

class UpdateRateResponseModel {
  final String message;

  UpdateRateResponseModel({required this.message});

  factory UpdateRateResponseModel.fromJson(Map<String, dynamic> json) {
    return UpdateRateResponseModel(message: json['message']);
  }
}

class UpdateRateRoomModel {
  final int roomTypeId;
  final String roomTypeName;
  final double defaultPrice;

  UpdateRateRoomModel({
    required this.roomTypeId,
    required this.roomTypeName,
    required this.defaultPrice,
  });

  factory UpdateRateRoomModel.fromJson(Map<String, dynamic> json) {
    return UpdateRateRoomModel(
      roomTypeId: json['roomTypeId'],
      roomTypeName: json['roomTypeName'],
      defaultPrice:
          json['defaultPrice']?.toDouble() ?? json['defaultprice']?.toDouble(),
    );
  }
}
