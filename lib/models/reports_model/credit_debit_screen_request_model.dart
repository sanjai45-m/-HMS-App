class CreditDebitScreenRequestModel {
  final String fromDate;
  final String toDate;

  CreditDebitScreenRequestModel({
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
