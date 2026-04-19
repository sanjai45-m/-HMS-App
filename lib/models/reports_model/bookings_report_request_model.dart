class DateRangeFilter {
  final String? fromDate;
  final String? toDate;

  DateRangeFilter({this.fromDate, this.toDate});

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (fromDate != null) map["fromDate"] = fromDate;
    if (toDate != null) map["toDate"] = toDate;
    return map;
  }
}

class BookingsReportRequestModel {
  final int page;
  final int limit;

  final int? bookingStatusId;
  final int? branchId;
  final int? roomTypeId;
  final String? bookingSource;
  final String? paymentStatus;
  final int? stayDuration;
  final String reportType;
  final String? fromDate;
  final String? toDate;

  final DateRangeFilter? arrivalDateFilter;
  final DateRangeFilter? departureDateFilter;

  BookingsReportRequestModel({
    required this.page,
    required this.limit,
    this.bookingStatusId,
    this.branchId,
    this.roomTypeId,
    this.bookingSource,
    this.paymentStatus,
    this.stayDuration,
    required this.reportType,
    this.fromDate,
    this.toDate,
    this.arrivalDateFilter,
    this.departureDateFilter,
  });

  Map<String, dynamic> toJson() {
    final bookingFilter = <String, dynamic>{
      'reportType': reportType,
    };

    if (bookingStatusId != null) {
      bookingFilter["bookingStatusId"] = bookingStatusId;
    }

    if (branchId != null) {
      bookingFilter["branchId"] = branchId;
    }
    if (roomTypeId != null) {
      bookingFilter["roomTypeId"] = roomTypeId;
    }
    if (bookingSource != null) {
      bookingFilter["bookingSource"] = bookingSource;
    }
    if (paymentStatus != null) {
      bookingFilter["paymentStatus"] = paymentStatus;
    }
    if (stayDuration != null) {
      bookingFilter["stayDuration"] = stayDuration;
    }
    if (fromDate != null) {
      bookingFilter["fromDate"] = fromDate;
    }
    if (toDate != null) {
      bookingFilter["toDate"] = toDate;
    }
    if (arrivalDateFilter != null) {
      bookingFilter["arrivalDateFilter"] =
          arrivalDateFilter!.toJson();
    }
    if (departureDateFilter != null) {
      bookingFilter["departureDateFilter"] =
          departureDateFilter!.toJson();
    }
    return {
      "pagination": {
        "page": page,
        "limit": limit,
      },
      "bookingFilter": bookingFilter,
    };
  }
}
