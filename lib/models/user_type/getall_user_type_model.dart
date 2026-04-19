class GetAllUserTypesResponse {
  final String message;
  final List<UserTypeModel> userTypes;

  GetAllUserTypesResponse({
    required this.message,
    required this.userTypes,
  });

  factory GetAllUserTypesResponse.fromJson(Map<String, dynamic> json) {
    return GetAllUserTypesResponse(
      message: json['message'] ?? '',
      userTypes: (json['userType'] as List<dynamic>?)
          ?.map((e) => UserTypeModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'userType': userTypes.map((e) => e.toJson()).toList(),
    };
  }
}

class UserTypeModel {
  final int userTypeId;
  final String role;
  final String description;
  final int organizationId;
  final String organizationName;
  final bool status;
  final DateTime? latestModified;
  final List<ApplicationModel> applications;

  UserTypeModel({
    required this.userTypeId,
    required this.role,
    required this.description,
    required this.organizationId,
    required this.organizationName,
    required this.status,
    required this.latestModified,
    required this.applications,
  });

  factory UserTypeModel.fromJson(Map<String, dynamic> json) {
    return UserTypeModel(
      userTypeId: json['userTypeId'] ?? 0,
      role: json['role'] ?? '',
      description: json['description'] ?? '',
      organizationId: json['organizationId'] ?? 0,
      organizationName: json['organizationName'] ?? '',
      status: json['status'] ?? false,
      latestModified: json['latestModified'] != null
          ? DateTime.tryParse(json['latestModified'])
          : null,
      applications: (json['applications'] as List<dynamic>?)
          ?.map((e) =>
          ApplicationModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userTypeId': userTypeId,
      'role': role,
      'description': description,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'status': status,
      'latestModified':
      latestModified?.toIso8601String(),
      'applications': applications.map((e) => e.toJson()).toList(),
    };
  }
}

class ApplicationModel {
  final int appId;
  final String appName;
  final List<MenuSubmenuModel> menuSubmenu;

  ApplicationModel({
    required this.appId,
    required this.appName,
    required this.menuSubmenu,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      appId: json['appId'] ?? 0,
      appName: json['appName'] ?? '',
      menuSubmenu: (json['menuSubmenu'] as List<dynamic>?)
          ?.map((e) =>
          MenuSubmenuModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appId': appId,
      'appName': appName,
      'menuSubmenu': menuSubmenu.map((e) => e.toJson()).toList(),
    };
  }
}

class MenuSubmenuModel {
  final int menuId;
  final String menuName;
  final String? description;
  final bool read;
  final bool write;
  final bool access;
  final List<dynamic> subMenuDTO; // keeps original structure (empty array in sample)

  MenuSubmenuModel({
    required this.menuId,
    required this.menuName,
    this.description,
    required this.read,
    required this.write,
    required this.access,
    required this.subMenuDTO,
  });

  factory MenuSubmenuModel.fromJson(Map<String, dynamic> json) {
    return MenuSubmenuModel(
      menuId: json['menuId'] ?? 0,
      menuName: json['menuName'] ?? '',
      description: json['description'],
      read: json['read'] ?? false,
      write: json['write'] ?? false,
      access: json['access'] ?? false,
      subMenuDTO: (json['subMenuDTO'] as List<dynamic>?) ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuId': menuId,
      'menuName': menuName,
      'description': description,
      'read': read,
      'write': write,
      'access': access,
      'subMenuDTO': subMenuDTO,
    };
  }
}
