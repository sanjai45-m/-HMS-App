class OTABookingPdfModel {
  final String fromDate;
  final String toDate;
  final String? otaName;

  OTABookingPdfModel({
    required this.fromDate,
    required this.toDate,
    this.otaName,
  });

  Map<String, dynamic> toJson() {
    return {"fromDate": fromDate, "toDate": toDate, "otaName": otaName};
  }
}

class RevenueAndExpenseReportModel {
  final String fromDate;
  final String toDate;

  RevenueAndExpenseReportModel({required this.fromDate, required this.toDate});

  Map<String, dynamic> toJson() {
    return {"fromDate": fromDate, "toDate": toDate};
  }
}
