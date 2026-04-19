class RecordPaymentPurchaseModel{
  final int purchaseId;
  final double paidAmount;
  final String paymentType;
  final String paymentDate;
  final String notes;

  RecordPaymentPurchaseModel({
    required this.purchaseId, required this.paidAmount, required this.paymentType,
    required this.paymentDate, required this.notes
});

  Map<String, dynamic> toJson() {
    return {
      "purchaseId": purchaseId,
      "Paidamount": paidAmount,
      "PaymentType": paymentType,
      "PaymentDate": paymentDate,
      "Notes": notes,
    };
  }


}