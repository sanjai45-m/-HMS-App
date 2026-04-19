class DepartmentResponse {
  final String message;
  final DepartmentData data;

  DepartmentResponse({
    required this.message,
    required this.data,
  });

  factory DepartmentResponse.fromJson(Map<String, dynamic> json) {
    return DepartmentResponse(
      message: json['message'],
      data: DepartmentData.fromJson(json['data']),
    );
  }
}

class DepartmentData {
  final List<Department> departments;
  final PaginationResponse paginationResponse;

  DepartmentData({
    required this.departments,
    required this.paginationResponse,
  });

  factory DepartmentData.fromJson(Map<String, dynamic> json) {
    return DepartmentData(
      departments: (json['department'] as List)
          .map((item) => Department.fromJson(item))
          .toList(),
      paginationResponse: PaginationResponse.fromJson(json['paginationResponse']),
    );
  }
}

class Department {
  final int departmentId;
  final String department;
  final String description;
  final bool status;
  final int branchId;
  final String branchName;
  final String? departmentCode;
  final int? contactNumber;
  final String? email;
  final String? createdDate;
  final String? updatedDate;


  Department({
    required this.departmentId,
    required this.department,
    required this.description,
    required this.status,
    required this.branchId,
    required this.branchName,
    this.departmentCode,
    this.contactNumber,
    this.email, this.createdDate, this.updatedDate,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      departmentId: json['departmentId'],
      department: json['department'],
      description: json['description'],
      status: json['status'],
      branchId: json['branchId'],
      branchName: json['branchName'],
      departmentCode: json['departmentCode'],
      contactNumber: json['contactNumber'] != null
          ? int.tryParse(json['contactNumber'].toString())
          : 0,
      email: json['email'],
      createdDate: json['createdDate'],
      updatedDate: json['updatedDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'departmentId': departmentId,
      'department': department,
      'description': description,
      'status': status,
      'branchId': branchId,
      'branchName': branchName,
      'departmentCode': departmentCode,
      'contactNumber': contactNumber?.toString(),
      'email': email,
      'createdDate': createdDate,
      'updatedDate': updatedDate,
    };
  }

  // Helper method to get status display text
  String get statusText => status ? "Active" : "Inactive";
}

class PaginationResponse {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationResponse({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationResponse.fromJson(Map<String, dynamic> json) {
    return PaginationResponse(
      total: json['total'],
      page: json['page'],
      limit: json['limit'],
      totalPages: json['totalPages'],
    );
  }
}

class DepartmentRequest {
  final PaginationRequest pagination;
  final DepartmentFilter filter;

  DepartmentRequest({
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

class DepartmentFilter {
  final int? departmentId;
  final int? branchId;
  final bool? status;
  final String? searchTerm;
  final String? fromDate;
  final String? toDate;
  final String? orderBy;
  final String? order;
  final bool? getAll;

  DepartmentFilter({
    this.departmentId,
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
      'departmentId': departmentId,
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