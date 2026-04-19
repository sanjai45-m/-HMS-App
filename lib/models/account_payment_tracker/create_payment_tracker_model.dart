class CreatePaymentTrackerModel {
  final int accountId;
  final DateTime paymentDate;
  final String paymentType;
  final double amount;
  final String from;
  final String to;
  final String paymentPurpose;

  CreatePaymentTrackerModel({
    required this.accountId,
    required this.paymentDate,
    required this.paymentType,
    required this.amount,
    required this.from,
    required this.to,
    required this.paymentPurpose,
  });

  Map<String, dynamic> toJson() {
    return {
      "accountId": accountId,
      "paymentDate": paymentDate.toLocal().toIso8601String(),
      "paymentType": paymentType,
      "amount": amount,
      "from": from,
      "to": to,
      "paymentPurpose": paymentPurpose,
    };
  }
}
