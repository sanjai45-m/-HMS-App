import 'dart:convert';

class DayCashBookRequest {
  final DayCashBookFilter filter;
  final PaginationRequest pagination;

  DayCashBookRequest({
    required this.filter,
    required this.pagination,
  });

  Map<String, dynamic> toJson() => {
    "filter": filter.toJson(),
    "pagination": pagination.toJson(),
  };
}

class DayCashBookFilter {
  final String? source;
  final String? fromDate;
  final String? toDate;
  final int? accountId;
  final String? transactionType;
  final bool getAll;

  DayCashBookFilter({
    this.source,
    this.fromDate,
    this.toDate,
    this.accountId,
    this.transactionType,
    required this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (source != null) "source": source,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (accountId != null) "accountId": accountId,
    if (transactionType != null) "transactionType": transactionType,
    "getAll": getAll,
  };
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() => {
    "page": page,
    "limit": limit,
  };
}