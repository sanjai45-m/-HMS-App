class FoodOrderRequest {
  final int branchId;
  final int? bookingMapId;
  final int restaurantId;
  final String source;
  final String mobileNumber;
  final String guestName;
  final String roomNo;
  final String table;
  final String specialRequest;
  final double subTotal;
  final double totalPrice;
  final List<FoodDetail> foodDetails;

  FoodOrderRequest({
    required this.branchId,
    required this.bookingMapId,
    required this.restaurantId,
    required this.source,
    required this.mobileNumber,
    required this.guestName,
    required this.roomNo,
    required this.table,
    required this.specialRequest,
    required this.subTotal,
    required this.totalPrice,
    required this.foodDetails,
  });

  Map<String, dynamic> toJson() => {
    "branchId": branchId,
    "BookRoomMapId": bookingMapId,
    "restaurantId": restaurantId,
    "source": source,
    "mobileNumber": mobileNumber,
    "guestName": guestName,
    "roomNo": roomNo,
    "table": table,
    "specialRequest": specialRequest,
    "subTotal": subTotal,
    "totalPrice": totalPrice,
    "foodDetails": foodDetails.map((x) => x.toJson()).toList(),
  };
}

class FoodDetail {
  final int foodBeverageId;
  final int quantity;
  final double price;
  final double discountPercentage;
  final double discountedPrice;
  final List<TaxDetail> taxDetails;

  FoodDetail({
    required this.foodBeverageId,
    required this.quantity,
    required this.price,
    required this.discountPercentage,
    required this.discountedPrice,
    required this.taxDetails,
  });

  Map<String, dynamic> toJson() => {
    "foodBeverageId": foodBeverageId,
    "quantity": quantity,
    "price": price,
    "discountPercentage": discountPercentage,
    "discountedPrice": discountedPrice,
    "taxDetails": taxDetails.map((x) => x.toJson()).toList(),
  };
}

class TaxDetail {
  final int taxId;
  final double taxPercentage;
  final double taxAmount;

  TaxDetail({
    required this.taxId,
    required this.taxPercentage,
    required this.taxAmount,
  });

  Map<String, dynamic> toJson() => {
    "taxId": taxId,
    "taxPercentage": taxPercentage,
    "taxAmount": taxAmount,
  };
}

class FoodOrderResponse {
  final bool success;
  final String message;
  final int? orderId;

  FoodOrderResponse({
    required this.success,
    required this.message,
    this.orderId,
  });

  factory FoodOrderResponse.fromJson(Map<String, dynamic> json) {
    return FoodOrderResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      orderId: json['orderId'],
    );
  }
}
