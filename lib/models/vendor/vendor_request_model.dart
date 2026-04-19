class VendorListRequest {
  final PaginationRequest paginationRequest;
  final VendorFilter vendorFilter;

  VendorListRequest({
    required this.paginationRequest,
    required this.vendorFilter,
  });

  Map<String, dynamic> toJson() {
    return {
      "paginationRequest": paginationRequest.toJson(),
      "vendorFilter": vendorFilter.toJson(),
    };
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() => {
    "page": page,
    "limit": limit,
  };
}

class VendorFilter {
  final String? search;
  final String? orderBy;
  final String? order;
  final bool? getAll;
  final bool? status;

  VendorFilter({
    this.search,
    this.orderBy,
    this.order,
    this.getAll,
    this.status,
  });

  Map<String, dynamic> toJson() => {
    if (search != null) "search": search,
    if (orderBy != null) "orderBy": orderBy,
    if (order != null) "order": order,
    if (getAll != null) "getAll": getAll,
    if (status != null) "status": status,
  };
}