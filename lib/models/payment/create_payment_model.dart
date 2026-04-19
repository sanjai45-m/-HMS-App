// models/payment/create_payment_model.dart
class CreatePaymentRequest {
  final int? salaryTransactionId;
  final int employeeId;
  final double amount;
  final String paymentMode;
  final String paymentType;
  final String? remarks;
  final String transactionDate;

  CreatePaymentRequest({
    this.salaryTransactionId,
    required this.employeeId,
    required this.amount,
    required this.paymentMode,
    required this.paymentType,
    this.remarks,
    required this.transactionDate,
  });

  Map<String, dynamic> toJson() {
    final json = {
      'employeeId': employeeId,
      'amount': amount,
      'paymentMode': paymentMode,
      'paymentType': paymentType,
      'remarks': remarks,
      'transactionDate': transactionDate,
    };

    // Only include salaryTransactionId if it's not null (for updates)
    if (salaryTransactionId != null) {
      json['salaryTransactionId'] = salaryTransactionId;
    }

    return json;
  }
}