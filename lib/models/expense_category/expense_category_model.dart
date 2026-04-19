class ExpenseCategoryResponse {
  final String message;
  final ExpenseCategoryData? data;

  ExpenseCategoryResponse({
    required this.message,
    required this.data,
  });

  factory ExpenseCategoryResponse.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryResponse(
      message: json['message'] ?? '',
      data: json['data'] != null ? ExpenseCategoryData.fromJson(json['data']) : null,
    );
  }
}

class ExpenseCategoryData {
  final List<ExpenseCategory> expenseCategory;
  final Pagination? pagination;

  ExpenseCategoryData({
    required this.expenseCategory,
    this.pagination,
  });

  factory ExpenseCategoryData.fromJson(Map<String, dynamic> json) {
    var categoryList = json['expenseCategory'] as List? ?? [];
    return ExpenseCategoryData(
      expenseCategory: categoryList
          .map((category) => ExpenseCategory.fromJson(category))
          .toList(),
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
    );
  }
}

class ExpenseCategory {
  final int expenseCategoryId;
  final String expenseCategoryName;
  final String description;
  final String? imageUrl;
  final int createdBy;
  final String createdDate;
  final String? updatedDate;
  final int? updatedBy;
  final bool status;

  ExpenseCategory({
    required this.expenseCategoryId,
    required this.expenseCategoryName,
    required this.description,
    this.imageUrl,
    required this.createdBy,
    required this.createdDate,
    this.updatedDate,
    this.updatedBy,
    required this.status,
  });

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      expenseCategoryId: json['expenseCategoryId'] ?? 0,
      expenseCategoryName: json['expenseCategoryName'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'],
      createdBy: json['createdBy'] ?? 0,
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'],
      updatedBy: json['updatedBy'],
      status: json['status'] ?? false,
    );
  }

  @override
  String toString() => expenseCategoryName;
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

class ExpenseCategoryRequest {
  final PaginationRequest pagination;
  final FilterRequest filter;

  ExpenseCategoryRequest({
    required this.pagination,
    required this.filter,
  });

  Map<String, dynamic> toJson() {
    return {
      'pagination': pagination.toJson(),
      'filter': filter.toJson(),
    };
  }
}

class PaginationRequest {
  final int page;
  final int limit;

  PaginationRequest({
    required this.page,
    required this.limit,
  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
    };
  }
}

class FilterRequest {
  final String? search;
  final String? orderBy;
  final String? order;
  final bool? status;
  final int? branchId;
  final bool? getAll;
  final String? fromDate;
  final String? toDate;

  FilterRequest({
    this.search,
    this.orderBy,
    this.order,
    this.status,
    this.getAll,
    this.branchId,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'search': search,
      'orderBy': orderBy,
      'order': order,
      'status': status,
      'getAll': getAll,
      'branchId': branchId,
      'fromDate': fromDate,
      'toDate': toDate,
    };
  }
}