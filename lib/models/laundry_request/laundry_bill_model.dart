// models/laundry/laundry_bill_model.dart

class LaundryBillRequest {
  final int laundryRequestId;
  final int bookingRoomMapId;
  final double totalAmount;
  final bool postToBill;
  final List<PaymentDetail> paymentDetails;

  LaundryBillRequest({
    required this.laundryRequestId,
    required this.bookingRoomMapId,
    required this.totalAmount,
    required this.postToBill,
    required this.paymentDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'laudryRequestId': laundryRequestId,
      'bookingRoomMapId': bookingRoomMapId,
      'totalAmount': totalAmount,
      'postTobill': postToBill,
      'paymentDetails': paymentDetails
          .map((detail) => detail.toJson())
          .toList(),
    };
  }
}

class PaymentDetail {
  final double amount;
  final String paymentType;
  final String paymentReference;

  PaymentDetail({
    required this.amount,
    required this.paymentType,
    required this.paymentReference,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'paymentType': paymentType,
      'paymentReference': paymentReference,
    };
  }
}

class LaundryBillResponse {
  final String message;

  LaundryBillResponse({required this.message});

  factory LaundryBillResponse.fromJson(Map<String, dynamic> json) {
    return LaundryBillResponse(message: json['message'] ?? '');
  }
}
