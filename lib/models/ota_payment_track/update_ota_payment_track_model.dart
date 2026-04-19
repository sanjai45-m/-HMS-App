class UpdateOtaPaymentModel {
  final int otaPaymentId;
  final int accountId;
  final String source;
  final String paymentDate;
  final double amount;
  final String paymentType;
  final String? remarks;

  UpdateOtaPaymentModel({
    required this.otaPaymentId,
    required this.accountId,
    required this.source,
    required this.paymentDate,
    required this.amount,
    required this.paymentType,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      "otaPaymentId": otaPaymentId,
      "accountId": accountId,
      "source": source,
      "paymentDate":paymentDate,
      "amount": amount,
      "paymentType": paymentType,
      "remarks": remarks,
    };
  }
}
