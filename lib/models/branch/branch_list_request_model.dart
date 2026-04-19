class BranchRequest {
  final BranchFilter branchFilter;
  final int page;
  final int limit;

  BranchRequest({
    required this.branchFilter,
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      "pagination": {"page": page, "limit": limit},
      "branchfilter": branchFilter.toJson(),
    };
  }
}

class BranchFilter {
  final bool? status;
  final int? cityId;
  final int? stateId;
  final int? countryId;
  final int? organizationId;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  BranchFilter({
    this.status,
    this.cityId,
    this.stateId,
    this.countryId,
    this.organizationId,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() => {
    if (status != null) "status": status,
    if (cityId != null) "cityId": cityId,
    if (stateId != null) "stateId": stateId,
    if (countryId != null) "countryId": countryId,
    if (organizationId != null) "organizationId": organizationId,
    if (searchTerm != null) "searchTerm": searchTerm,
    if (fromDate != null) "fromDate": fromDate,
    if (toDate != null) "toDate": toDate,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
  };
}
