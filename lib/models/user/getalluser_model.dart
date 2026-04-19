class GetAllUsersResponse {
  final String message;
  final List<UserModel> users;
  final Pagination pagination;

  GetAllUsersResponse({
    required this.message,
    required this.users,
    required this.pagination,
  });

  factory GetAllUsersResponse.fromJson(Map<String, dynamic> json) {
    // Extract users from the nested structure
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final userList = data['user'] as List<dynamic>? ?? [];

    return GetAllUsersResponse(
      message: json['message'] ?? '',
      users: userList.map((item) => UserModel.fromJson(item)).toList(),
      pagination: Pagination.fromJson(
        json['pagination'] ?? data['pagination'] ?? {},
      ),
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
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

class UserModel {
  final int userId;
  final String userName;
  final String mail;
  final int phone;
  final String role;
  final int roleId;
  final int? employeeId;
  final String employeeName;
  final String employeeCode;
  final String? image;
  final int userTypeId;
  final int organizationId;
  final String organizationName;
  final bool status;
  final List<MappedBranch> mappedBranches;
  final List<MappedRestaurant> mappedRestaurants;
  final String createdDate;
  final String? updatedDate;

  UserModel({
    required this.userId,
    required this.userName,
    required this.mail,
    required this.phone,
    required this.role,
    required this.roleId,
    this.employeeId,
    required this.employeeName,
    required this.employeeCode,
    this.image,
    required this.userTypeId,
    required this.organizationId,
    required this.organizationName,
    required this.status,
    required this.mappedBranches,
    required this.mappedRestaurants,
    required this.createdDate,
    this.updatedDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? '',
      mail: json['mail'] ?? '',
      phone: json['phone'] ?? 0,
      role: json['roleName'] ?? '',
      roleId: json['roleId'] ?? 0,
      employeeId: json['employeeId'],
      employeeName: json['employeeName'] ?? '',
      employeeCode: json['employeeCode'] ?? '',
      image: json['image'],
      userTypeId: json['userTypeId'] ?? 0,
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      status: json['status'] ?? false,
      mappedBranches:
          (json['mappedBranches'] as List<dynamic>?)
              ?.map((e) => MappedBranch.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      mappedRestaurants:
          (json['mappedRestaurants'] as List<dynamic>?)
              ?.map((e) => MappedRestaurant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdDate: json['createdDate'] ?? '',
      updatedDate: json['updatedDate'],
    );
  }
}

class MappedBranch {
  final int branchId;
  final String branchName;

  MappedBranch({required this.branchId, required this.branchName});

  factory MappedBranch.fromJson(Map<String, dynamic> json) {
    return MappedBranch(
      branchId: json['branchId'] ?? 0,
      branchName: json['branchName'] ?? '',
    );
  }
}

class MappedRestaurant {
  final int? restaurantId;
  final String? restaurantName;

  MappedRestaurant({this.restaurantId, this.restaurantName});

  factory MappedRestaurant.fromJson(Map<String, dynamic> json) {
    return MappedRestaurant(
      restaurantId: json['restaurantId'],
      restaurantName: json['restaurantName'],
    );
  }
}

class GetAllUsersRequest {
  final PageRequest pagination;
  final UserRequest userrequest;

  GetAllUsersRequest({required this.pagination, required this.userrequest});

  Map<String, dynamic> toJson() {
    return {
      'pagination': pagination.toJson(),
      'userrequest': userrequest.toJson(),
    };
  }
}

class PageRequest {
  final int page;
  final int limit;
  PageRequest({
    this.page = 1,
    this.limit = 10,

  });

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
    };
  }
}

class UserRequest {
  final int? roleId;
  final int? branchId;
  final bool? status;
  final String searchTerm;
  final String? fromDate;
  final String? toDate;
  final String orderBy;
  final String order;
  final bool getAll;

  UserRequest({
    this.roleId,
    this.branchId,
    this.status,
    this.searchTerm = '',
    this.fromDate,
    this.toDate,
    this.orderBy = '',
    this.order = '',
    this.getAll = true,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (roleId != null) map['roleId'] = roleId;
    if (branchId != null) map['branchId'] = branchId;
    if (status != null) map['status'] = status;
    map['searchTerm'] = searchTerm;
    if (fromDate != null) map['fromDate'] = fromDate;
    if (toDate != null) map['toDate'] = toDate;
    map['orderBy'] = orderBy;
    map['order'] = order;
    map['getAll'] = getAll;
    return map;
  }
}
