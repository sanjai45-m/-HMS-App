class StayViewRoomCheckoutModel {
  final int bookRoomMapId;
  final String reason;
  final double? discount;
  final List<CheckoutPayment> payments;

  StayViewRoomCheckoutModel({
    required this.bookRoomMapId,
    required this.reason,
    this.discount,
    required this.payments,
  });

  Map<String, dynamic> toJson() {
    return {
      "bookRoomMapId": bookRoomMapId,
      "reason": reason,
      "discount": discount,
      "payments": payments.map((p) => p.toJson()).toList(),
    };
  }
}

class CheckoutPayment {
  final String paymentMode;
  final String paymentReference;
  final String? otaPaymentStatus;
  final double paidAmount;
  final int? bankAccountId;

  CheckoutPayment({
    required this.paymentMode,
    required this.paymentReference,
    this.otaPaymentStatus,
    required this.paidAmount,
    this.bankAccountId,
  });

  Map<String, dynamic> toJson() {
    return {
      "paymentMode": paymentMode,
      "paymentReference": paymentReference,
      if (otaPaymentStatus != null) 'otaPaymentStatus': otaPaymentStatus,
      "paidAmount": paidAmount,
      if (bankAccountId != null) 'accountId': bankAccountId,
    };
  }
}
