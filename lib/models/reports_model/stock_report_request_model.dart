
class StockReportRequestModel {
  final int page;
  final int limit;
  final int itemId;
  final String? activity;
  final String? fromDate;
  final String? toDate;

  StockReportRequestModel( {
    required this.page,
    required this.limit,
    required this.itemId,
    this.activity,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toJson() {
    final stockFilter = <String, dynamic>{};
    stockFilter["itemId"] = itemId;
    if (activity != null) {
      stockFilter["activity"] = activity;
    }
    if (fromDate != null) {
      stockFilter["fromDate"] = fromDate;
    }
    if (toDate != null) {
      stockFilter["toDate"] = toDate;
    }
    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "filter": stockFilter,
    };
  }
}
