// payroll/foodOrder/order_delivery_model.dart
class OrderDeliveryRequest {
  final int orderId;
  final bool postToBilling;
  final int? bookingRoomMapId;
  final List<PaymentDetail> paymentDetails;

  OrderDeliveryRequest({
    required this.orderId,
    required this.postToBilling,
     this.bookingRoomMapId,
    required this.paymentDetails,
  });

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'postToBilling': postToBilling,
      'bookingRoomMapId': bookingRoomMapId,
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

class OrderDeliveryResponse {
  final String message;
  final bool success;

  OrderDeliveryResponse({required this.message, required this.success});

  factory OrderDeliveryResponse.fromJson(Map<String, dynamic> json) {
    // Check if the response indicates success based on the message
    // or if there's a success field
    final bool isSuccess =
        json['success'] ??
        (json['message']?.toString().toLowerCase().contains('success') ??
                false) ||
            (json['message']?.toString().toLowerCase().contains('retrieved') ??
                false);

    return OrderDeliveryResponse(
      message: json['message'] ?? 'Order delivery status updated',
      success: isSuccess,
    );
  }
}
