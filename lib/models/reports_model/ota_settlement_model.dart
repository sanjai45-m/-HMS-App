class MarkOtaSettlementRequest {
  final int accountId;
  final String source;
  final DateTime paymentDate;
  final double amount;
  final String paymentType;
  final String remarks;
  final List<String> documents;
  final List<int> bookingIds;

  MarkOtaSettlementRequest({
    required this.accountId,
    required this.source,
    required this.paymentDate,
    required this.amount,
    required this.paymentType,
    required this.remarks,
    required this.bookingIds,
    this.documents = const [],
  });

  Map<String, dynamic> toBody() {
    return {
      "accountId": accountId,
      "source": source,
      "paymentDate": paymentDate.toIso8601String(),
      "amount": amount,
      "paymentType": paymentType,
      "remarks": remarks,
      "documents": documents,
    };
  }

  Map<String, String> bookingIdParams() {
    final map = <String, String>{};
    for (int i = 0; i < bookingIds.length; i++) {
      map['bookingId'] = bookingIds[i].toString();
    }
    return map;
  }

}
