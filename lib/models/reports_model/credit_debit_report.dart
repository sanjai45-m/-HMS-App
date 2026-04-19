class CreditDebitReportModel {
  final String fromDate;
  final String toDate;

  CreditDebitReportModel({
    required this.fromDate,
    required this.toDate,
  });

  Map<String, dynamic> toJson() {
    return {
      "fromDate": fromDate,
      "toDate": toDate,
    };
  }
}
