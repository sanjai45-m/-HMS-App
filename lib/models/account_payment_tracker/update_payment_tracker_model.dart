class UpdatePaymentTrackerModel {
  final int accountPaymentTrackId;
  final DateTime paymentDate;
  final String paymentType;
  final double amount;
  final String from;
  final String to;
  final String paymentPurpose;
  final bool status;

  UpdatePaymentTrackerModel({
    required this.accountPaymentTrackId,
    required this.paymentDate,
    required this.paymentType,
    required this.amount,
    required this.from,
    required this.to,
    required this.paymentPurpose,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      "accountPaymentTrackId": accountPaymentTrackId,
      "paymentDate": paymentDate.toIso8601String(),
      "paymentType": paymentType,
      "amount": amount,
      "from": from,
      "to": to,
      "paymentPurpose": paymentPurpose,
      "status": status,
    };
  }
}
