class LaundryVendorRequest {
  final PaginationRequest pagination;
  final FilterRequest filter;

  LaundryVendorRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() => {
    'pagination': pagination.toJson(),
    'filter': filter.toJson(),
  };
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() => {'page': page, 'limit': limit};
}

class FilterRequest {
  final String? search;
  final String? orderBy;
  final String? order;
  final bool? getAll;
  final bool? status;

  FilterRequest({
    this.search,
    this.orderBy,
    this.order,
    this.getAll,
    this.status,
  });

  Map<String, dynamic> toJson() => {
    if (search != null) 'search': search,
    if (orderBy != null) 'orderBy': orderBy,
    if (order != null) 'order': order,
    if (getAll != null) 'getAll': getAll,
    if (status != null) 'status': status,
  };
}
