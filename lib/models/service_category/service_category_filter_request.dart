class ServiceCategoryListingRequest {
  final ServiceCategoryPaginationRequest pagination;
  final ServiceCategoryFilterRequest filter;

  ServiceCategoryListingRequest({
    required this.pagination,
    required this.filter,
  });

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
  }
}

class ServiceCategoryPaginationRequest {
  final int page;
  final int limit;

  ServiceCategoryPaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() {
    return {'page': page, 'limit': limit};
  }
}

class ServiceCategoryFilterRequest {
  final bool? status;
  final bool getAll;
  final String? searchTerm;
  final int serviceCategoryId;
  final int? branchId;
  final String orderBy;
  final String order;
  final String fromDate;
  final String toDate;

  ServiceCategoryFilterRequest({
    this.status,
    required this.getAll,
    this.searchTerm,
    required this.serviceCategoryId,
     this.branchId,
    required this.orderBy,
    required this.order,
    required this.fromDate,
    required this.toDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'getAll': getAll,
      'searchTerm': searchTerm,
      'serviceCategoryId': serviceCategoryId,
      'branchId': branchId,
      'orderBy': orderBy,
      'order': order,
      'fromDate': fromDate,
      'toDate': toDate,
    }..removeWhere((key, value) => value == null);
  }
}
