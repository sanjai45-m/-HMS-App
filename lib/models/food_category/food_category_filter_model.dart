class FoodCategoryFilter {
  Pagination? pagination;
  Filter? filter;

  FoodCategoryFilter({
    this.pagination,
    this.filter,
  });

  Map<String, dynamic> toJson() => {
    'pagination': pagination?.toJson(),
    'filter': filter?.toJson(),
  };
}

class Pagination {
  int page;
  int limit;

  Pagination({
    this.page = 1,
    this.limit = 100,
  });

  Map<String, dynamic> toJson() => {
    'page': page,
    'limit': limit,
  };
}

class Filter {
  bool? status;
  int? restaurantId;
  int? branchId;
  String? searchTerm;
  DateTime? fromDate;
  DateTime? toDate;
  String? orderBy;
  String? order;
  bool? getAll;

  Filter({
    this.status,
    this.restaurantId,
    this.branchId,
    this.searchTerm,
    this.fromDate,
    this.toDate,
    this.orderBy,
    this.order,
    this.getAll = true,
  });

  Map<String, dynamic> toJson() => {
    'status': status,
    'restaurantId': restaurantId,
    'branchId': branchId,
    'searchTerm': searchTerm,
    'fromDate': fromDate?.toIso8601String(),
    'toDate': toDate?.toIso8601String(),
    'orderBy': orderBy,
    'order': order,
    'getAll': getAll,
  };
}