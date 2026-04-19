class UpdateCashbookModel {
  final int cashBookTransactionId;
  final DateTime enteredDate;
  final String paymentType;
  final double amount;
  final String purpose;

  UpdateCashbookModel({
    required this.cashBookTransactionId,
    required this.enteredDate,
    required this.paymentType,
    required this.amount,
    required this.purpose,
  });

  Map<String, dynamic> toJson() {
    return {
      "cashBookTransactionId": cashBookTransactionId,
      "enteredDate": enteredDate.toIso8601String().split('T').first,
      "paymentType": paymentType,
      "amount": amount,
      "purpose": purpose,
    };
  }
}
