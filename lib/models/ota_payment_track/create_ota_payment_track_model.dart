class CreateOtaPaymentModel {
  final int accountId;
  final String source;
  final String paymentDate;
  final double amount;
  final String paymentType;
  final String? remarks;

  CreateOtaPaymentModel({
    required this.accountId,
    required this.source,
    required this.paymentDate,
    required this.amount,
    required this.paymentType,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      "accountId": accountId,
      "source": source,
      "paymentDate": paymentDate,
      "amount": amount,
      "paymentType": paymentType,
      "remarks": remarks,
    };
  }
}
