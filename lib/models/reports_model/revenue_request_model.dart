
class RevenueRequestModel {
  final int page;
  final int limit;
  final String? status;
  final String? fromDate;
  final String? toDate;

  RevenueRequestModel( {
    required this.page,
    required this.limit,
    this.status,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toJson() {
    final revenueFilter = <String, dynamic>{};

    if (status != null) {
      revenueFilter["status"] = status;
    }
    if (fromDate != null) {
      revenueFilter["fromDate"] = fromDate;
    }
    if (toDate != null) {
      revenueFilter["toDate"] = toDate;
    }
    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "filter": revenueFilter,
    };
  }
}
