class PackageCategoryRequest {
  final PaginationRequest pagination;
  final FilterRequest filter;

  PackageCategoryRequest({required this.pagination, required this.filter});

  Map<String, dynamic> toJson() {
    return {'pagination': pagination.toJson(), 'filter': filter.toJson()};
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

class FilterRequest {
  final int? serviceCategoryId;
  final int? branchId;
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  FilterRequest({
    this.serviceCategoryId,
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
    return {
      'serviceCategoryId': serviceCategoryId,
      'branchId': branchId,
      'status': status,
      'searchTerm': searchTerm,
      'fromDate': fromDate,
      'toDate': toDate,
      'orderBy': orderBy,
      'order': order,
      'getAll': getAll,
    }..removeWhere((key, value) => value == null);
  }
}

class PackageCategoryResponse {
  final String message;
  final PackageCategoryData? data;

  PackageCategoryResponse({required this.message, this.data});

  factory PackageCategoryResponse.fromJson(Map<String, dynamic> json) {
    return PackageCategoryResponse(
      message: json['message'] ?? '',
      data: json['data'] != null
          ? PackageCategoryData.fromJson(json['data'])
          : null,
    );
  }
}

class PackageCategoryData {
  final List<PackageCategory> packageCategory;
  final Pagination pagination;

  PackageCategoryData({
    required this.packageCategory,
    required this.pagination,
  });

  factory PackageCategoryData.fromJson(Map<String, dynamic> json) {
    return PackageCategoryData(
      packageCategory: (json['packageCategory'] as List)
          .map((item) => PackageCategory.fromJson(item))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class PackageCategory {
  final int packageCategoryId;
  final String packageCategoryName;
  final String description;
  final bool status;
  final int branchId;
  final String branchName;
  final DateTime createdDate;
  final DateTime? updatedDate;

  PackageCategory({
    required this.packageCategoryId,
    required this.packageCategoryName,
    required this.description,
    required this.status,
    required this.branchId,
    required this.branchName,
    required this.createdDate,
    this.updatedDate,
  });

  factory PackageCategory.fromJson(Map<String, dynamic> json) {
    return PackageCategory(
      packageCategoryId: json['packageCategoryId'] ?? 0,
      packageCategoryName: json['packageCategoryName'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? false,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'])
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'])
          : null,
    );
  }

  // Convert to UI model
  PackageCategoryModel toPackageCategoryModel() {
    return PackageCategoryModel(
      id: packageCategoryId,
      name: packageCategoryName,
      status: status,
      description: description,
      date: createdDate, // Use createdDate for display
      createdDate: createdDate,
      updatedDate: updatedDate,
    );
  }
}

class PackageCategoryModel {
  final int id;
  final String name;
  final bool status;
  final String description;
  final DateTime? date;
  final String? category;
  final DateTime createdDate;
  final DateTime? updatedDate;

  PackageCategoryModel({
    required this.id,
    required this.name,
    required this.status,
    required this.description,
    this.date,
    this.category,
    required this.createdDate,
    this.updatedDate,
  });
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
