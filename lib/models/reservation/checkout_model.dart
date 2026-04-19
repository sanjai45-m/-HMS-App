class CheckoutPayment {
  final String paymentMode;
  final String paymentReference;
  final double paidAmount;

  CheckoutPayment({
    required this.paymentMode,
    required this.paymentReference,
    required this.paidAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'paymentMode': paymentMode,
      'paymentReference': paymentReference,
      'paidAmount': paidAmount,
    };
  }

  factory CheckoutPayment.fromJson(Map<String, dynamic> json) {
    return CheckoutPayment(
      paymentMode: json['paymentMode'] ?? '',
      paymentReference: json['paymentReference'] ?? '',
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
    );
  }
}

class CheckoutModel {
  final String paymentStatus;
  final List<CheckoutPayment> payments;

  CheckoutModel({
    required this.paymentStatus,
    required this.payments,
  });

  Map<String, dynamic> toJson() {
    return {
      'paymentStatus': paymentStatus,
      'payments': payments.map((p) => p.toJson()).toList(),
    };
  }

  factory CheckoutModel.fromJson(Map<String, dynamic> json) {
    final paymentsJson = (json['payments'] as List<dynamic>?) ?? [];
    final payments = paymentsJson
        .map((e) => CheckoutPayment.fromJson(e as Map<String, dynamic>))
        .toList();

    return CheckoutModel(
      paymentStatus: json['paymentStatus'] ?? '',
      payments: payments,
    );
  }
}
