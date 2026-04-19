class ServiceCategory {
  final int serviceCategoryId;
  final String serviceCategoryName;
  final DateTime createdDate;
  final DateTime? updatedDate;
  final String description;
  final bool status;
  final int branchId;
  final String branchName;

  ServiceCategory({
    required this.serviceCategoryId,
    required this.serviceCategoryName,
    required this.createdDate,
    this.updatedDate,
    required this.description,
    required this.status,
    required this.branchId,
    required this.branchName,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      serviceCategoryId: json['serviceCategoryId'] as int,
      serviceCategoryName: json['serviceCategoryName'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
      description: json['description'] as String? ?? '',
      status: json['status'] as bool,
      branchId: json['branchId'] as int,
      branchName: json['branchName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceCategoryId': serviceCategoryId,
      'serviceCategoryName': serviceCategoryName,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
      'description': description,
      'status': status,
      'branchId': branchId,
      'branchName': branchName,
    };
  }

  @override
  String toString() {
    return 'ServiceCategory(serviceCategoryId: $serviceCategoryId, serviceCategoryName: $serviceCategoryName, createdDate: $createdDate, updatedDate: $updatedDate, description: $description, status: $status, branchId: $branchId, branchName: $branchName)';
  }
}

class ServiceCategoryResponse {
  final String message;
  final ServiceCategoryData data;

  ServiceCategoryResponse({
    required this.message,
    required this.data,
  });

  factory ServiceCategoryResponse.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryResponse(
      message: json['message'] as String,
      data: ServiceCategoryData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
    };
  }
}

class ServiceCategoryData {
  final List<ServiceCategory> serviceCategories;
  final Pagination pagination;

  ServiceCategoryData({
    required this.serviceCategories,
    required this.pagination,
  });

  factory ServiceCategoryData.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryData(
      serviceCategories: (json['service'] as List)
          .map((item) => ServiceCategory.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service': serviceCategories.map((category) => category.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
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
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}

class CreateCategoryModel {
  final String serviceCategoryName;
  final String description;
  final int branchId;

  CreateCategoryModel({
    required this.serviceCategoryName,
    required this.description,
    required this.branchId,
  });

  Map<String, dynamic> toJson() {
    return {
      'serviceCategoryName': serviceCategoryName,
      'description': description,
      'branchId': branchId,
    };
  }

  @override
  String toString() {
    return 'CreateCategoryModel(serviceCategoryName: $serviceCategoryName, description: $description, branchId: $branchId)';
  }
}