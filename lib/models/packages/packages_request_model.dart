class PackagesRequestModel {
  final PackagesFilter filter;
  final int page;
  final int limit;

  PackagesRequestModel({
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

class PackagesFilter {
  final bool? status;
  final bool? getAll;
  final String? search;
  final int? packageCategoryId;
  final String? orderBy;
  final String? order;
  final String? fromDate;
  final String? toDate;


  PackagesFilter(this.status, this.getAll, this.search,
      this.packageCategoryId, this.orderBy, this.order, this.fromDate,
      this.toDate);

  Map<String, dynamic> toJson() {
    return {
      if (status != null)  "status": status,
      if (getAll != null)  "getAll": getAll,
      if (search != null)  "search": search,
      if (packageCategoryId != null)  "packageCategoryId": packageCategoryId,
      if (orderBy != null)   "orderBy": orderBy,
      if (order != null)  "order": order,
      if (fromDate != null)  "fromDate": fromDate,
      if (toDate != null)  "toDate": toDate,
    };
  }


}
