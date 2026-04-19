// payroll/package/package_request_model.dart
class PackageListRequest {
  final PaginationRequest pagination;
  final PackageFilter filter;

  PackageListRequest({required this.pagination, required this.filter});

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

class PackageFilter {
  final bool? status;
  final bool? getAll;
  final String? search;
  final int? packageCategoryId;
  final String? orderBy;
  final String? order;
  final String? fromDate;
  final String? toDate;
  final int? branchId;

  PackageFilter({
    this.status,
    this.getAll,
    this.search,
    this.packageCategoryId,
    this.orderBy,
    this.order,
    this.fromDate,
    this.toDate,
    this.branchId,
  });

  Map<String, dynamic> toJson() => {
    'status': status,
    'getAll': getAll,
    'search': search,
    'packageCategoryId': packageCategoryId,
    'orderBy': orderBy,
    'order': order,
    'fromDate': fromDate,
    'toDate': toDate,
    'branchId': branchId,
  }..removeWhere((key, value) => value == null);
}
