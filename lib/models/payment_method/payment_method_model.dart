class PaymentMethodResponse {
  final bool success;
  final String message;
  final List<PaymentMethodItem> data;

  PaymentMethodResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PaymentMethodResponse.fromJson(Map<String, dynamic> json) {
    return PaymentMethodResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List?)
              ?.map((item) => PaymentMethodItem.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class PaymentMethodItem {
  final int paymentMethodId;
  final String name;
  final String code;
  final bool isActive;

  PaymentMethodItem({
    required this.paymentMethodId,
    required this.name,
    required this.code,
    required this.isActive,
  });

  factory PaymentMethodItem.fromJson(Map<String, dynamic> json) {
    return PaymentMethodItem(
      paymentMethodId: json['paymentMethodId'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      isActive: json['isActive'] ?? false,
    );
  }
}

class PaymentMethodRequest {
  final String name;
  final String code;

  PaymentMethodRequest({required this.name, required this.code});

  Map<String, dynamic> toJson() {
    return {'name': name, 'code': code};
  }
}

class CreatePaymentMethodRequest {
  final String name;
  final String code;

  CreatePaymentMethodRequest({required this.name, required this.code});

  Map<String, dynamic> toJson() {
    return {'Name': name, 'Code': code.toUpperCase()};
  }
}
