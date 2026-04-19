class AddPaymentRequestModel {
  final int bookingRoomMapId;
  final List<PaymentDetailModel> paymentDetails;

  AddPaymentRequestModel({
    required this.bookingRoomMapId,
    required this.paymentDetails,
  });

  Map<String, dynamic> toJson() => {
    'bookingRoomMapId': bookingRoomMapId,
    'paymentDetails': paymentDetails.map((e) => e.toJson()).toList(),
  };
}

class PaymentDetailModel {
  final double amount;
  final String paymentType;
  final String? otaPaymentStatus;
  final String? paymentReference;
  final int? accountId;

  PaymentDetailModel({
    required this.amount,
    required this.paymentType,
    this.otaPaymentStatus,
    this.paymentReference,
    this.accountId,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'paymentType': paymentType,
    'otaPaymentStatus': otaPaymentStatus,
    'paymentReference': paymentReference,
    'accountId': accountId,
  };
}

class AddPaymentResponseModel {
  final bool success;
  final String? message;
  final Map<String, dynamic>? data;

  AddPaymentResponseModel({required this.success, this.message, this.data});

  factory AddPaymentResponseModel.fromJson(Map<String, dynamic> json) {
    return AddPaymentResponseModel(
      success: json['success'] ?? false,
      message: json['message'],
      data: json['data'],
    );
  }
}
