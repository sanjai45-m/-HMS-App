class ItemRequestModel {
  final ItemFilter filter;
  final PaginationRequest pagination;

  ItemRequestModel({required this.filter, required this.pagination});

  Map<String, dynamic> toJson() {
    return {'filter': filter.toJson(), 'pagination': pagination.toJson()};
  }
}

class ItemFilter {
  final bool? getAll;
  final bool? status;
  final int? branchId;
  final String? search;
  final String? orderBy;
  final String? order;

  ItemFilter({
    this.getAll ,
    this.status,
    this.search,
    this.branchId,
    this.orderBy,
    this.order,
  });

  Map<String, dynamic> toJson() {
    return {
      if (getAll != null) "getAll": getAll,
      if (status != null) 'status': status,
      if (branchId != null) 'branchId': branchId,
      if (search != null) 'search': search,
      if (orderBy != null) 'orderBy': orderBy,
      if (order != null) 'order': order,
    };
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({required this.page, required this.limit});

  Map<String, dynamic> toJson() {
    return {'page': page, 'limit': limit};
  }
}
