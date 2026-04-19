class EmployeeTypeRequest {
  final EmployeeTypeFilter filter;
  final int page;
  final int limit;

  EmployeeTypeRequest({
    required this.filter,
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      "filter": filter.toJson(),
      "pagination": {"page": page, "limit": limit}
    };
  }
}

class EmployeeTypeFilter {
  final int? branchId;
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  EmployeeTypeFilter({
    this.branchId,
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (branchId != null) "branchId": branchId,
    if (status != null) "status": status,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}