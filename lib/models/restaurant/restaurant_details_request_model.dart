class RestaurantDetailsRequest {
  final PaginationRequest paginationRequest;
  final RestaurantFilter restaurantfilter;

  RestaurantDetailsRequest({
    required this.paginationRequest,
    required this.restaurantfilter,
  });

  Map<String, dynamic> toJson() {
    return {
      'paginationRequest': paginationRequest.toJson(),
      'restaurantfilter': restaurantfilter.toJson(),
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

class RestaurantFilter {
  final int? branchId;
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  RestaurantFilter({
    this.branchId,
    this.status,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (branchId != null) data['branchId'] = branchId;
    if (status != null) data['status'] = status;
    if (searchTerm != null) data['searchTerm'] = searchTerm;
    if (fromDate != null) data['fromDate'] = fromDate;
    if (toDate != null) data['toDate'] = toDate;
    if (orderBy != null) data['orderBy'] = orderBy;
    if (order != null) data['order'] = order;
    if (getAll != null) data['getAll'] = getAll;

    return data;
  }
}
