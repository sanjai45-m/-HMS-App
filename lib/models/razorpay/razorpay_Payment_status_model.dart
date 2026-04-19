class PaymentStatusModel {
  final String status;
  final String? paidAt;

  PaymentStatusModel({
    required this.status,
    this.paidAt,
  });

  factory PaymentStatusModel.fromJson(Map<String, dynamic> json) {
    return PaymentStatusModel(
      status: json['status'] ?? '',
      paidAt: json['paidAt'],
    );
  }
}
