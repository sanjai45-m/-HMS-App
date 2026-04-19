class AccountBookReportRequest {
  final AccountBookReportFilter filter;
  final PaginationRequest pagination;

  AccountBookReportRequest({required this.filter, required this.pagination});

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

class AccountBookReportFilter {
  final int? accountId;
  final String? fromDate;
  final String? toDate;
  final String? paymentType;
  final String? searchTerm;
  final bool? status;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  AccountBookReportFilter({
    this.accountId,
    this.fromDate,
    this.toDate,
    this.paymentType,
    this.status,
    this.searchTerm,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (accountId != null) "accountId": accountId,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (paymentType != null) "paymentType": paymentType,
    if (status != null) "status": status,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}