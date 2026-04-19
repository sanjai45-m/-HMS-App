class CashbookReportRequest {
  final CashbookReportFilter filter;
  final PaginationRequest pagination;

  CashbookReportRequest({required this.filter, required this.pagination});

  Map<String, dynamic> toJson() => {
    "filter": filter.toJson(),
    "pagination": pagination.toJson(),
  };
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
    };
  }
}

class CashbookReportFilter {
  final String? fromDate;
  final String? toDate;
  final String? paymentType;
  final String? searchTerm;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  CashbookReportFilter({
    this.fromDate,
    this.toDate,
    this.paymentType,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (paymentType != null) "paymentType": paymentType,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}