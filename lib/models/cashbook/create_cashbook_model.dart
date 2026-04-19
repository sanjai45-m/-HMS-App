class CreateCashbookModel {
  final DateTime enteredDate;
  final String paymentType;
  final double amount;
  final String purpose;

  CreateCashbookModel({
    required this.enteredDate,
    required this.paymentType,
    required this.amount,
    required this.purpose,
  });

  Map<String, dynamic> toJson() {
    return {
      "enteredDate": enteredDate.toIso8601String().split('T').first,
      "paymentType": paymentType,
      "amount": amount,
      "purpose": purpose,
    };
  }
}
