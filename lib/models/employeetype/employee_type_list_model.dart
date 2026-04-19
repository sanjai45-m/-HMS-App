class EmployeeTypeResponse {
  final List<EmployeeTypeItem> employees;
  final Pagination pagination;

  EmployeeTypeResponse({
    required this.employees,
    required this.pagination,
  });

  factory EmployeeTypeResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeTypeResponse(
      employees: (json['employees'] as List<dynamic>)
          .map((e) => EmployeeTypeItem.fromJson(e))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }
}

class EmployeeTypeItem {
  final int employeeTypeId;
  final String employeeType;
  final String description;
  final bool status;
  final int branchId;
  final String branchName;
  final String createdDate;
  final String? updatedDate;

  EmployeeTypeItem({
    required this.employeeTypeId,
    required this.employeeType,
    required this.description,
    required this.status,
    required this.branchId,
    required this.branchName,
    required this.createdDate,
    this.updatedDate,
  });

  factory EmployeeTypeItem.fromJson(Map<String, dynamic> json) {
    return EmployeeTypeItem(
      employeeTypeId: json['employeeTypeId'] ?? 0,
      employeeType: json['employeeType'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? false,
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'],
    );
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
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}


