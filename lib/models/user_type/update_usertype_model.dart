class UpdateUsertypeModel {
  final int userTypeId;
  final String role;
  final String description;
  final bool status;
  final int organizationId;
  final List<UpdateAppMenu> appMenuList;

  UpdateUsertypeModel({
    required this.userTypeId,
    required this.role,
    required this.description,
    required this.status,
    required this.organizationId,
    required this.appMenuList,
  });

  factory UpdateUsertypeModel.fromJson(Map<String, dynamic> json) {
    return UpdateUsertypeModel(
      userTypeId: json['userTypeId'] ?? 0,
      role: json['role'] ?? '',
      description: json['description'] ?? '',
      status: json['status'],
      organizationId: json['organizationId'] ?? 0,
      appMenuList:
          (json['appMenuList'] as List<dynamic>?)
              ?.map((e) => UpdateAppMenu.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userTypeId": userTypeId,
      "role": role,
      "description": description,
      "status": status,
      "organizationId": organizationId,
      "appMenuList": appMenuList.map((d) => d.toJson()).toList(),
    };
  }
}

class UpdateAppMenu {
  final int appId;
  final List<UpdateMenuSubmenu> menuSubmenu;

  UpdateAppMenu({required this.appId, required this.menuSubmenu});

  factory UpdateAppMenu.fromJson(Map<String, dynamic> json) {
    return UpdateAppMenu(
      appId: json['appId'] ?? 0,
      menuSubmenu:
          (json['menuSubmenu'] as List<dynamic>?)
              ?.map((e) => UpdateMenuSubmenu.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appId': appId,
      'menuSubmenu': menuSubmenu.map((e) => e.toJson()).toList(),
    };
  }
}

class UpdateMenuSubmenu {
  final int menuId;
  final bool read;
  final bool write;
  final bool access;
  final List<UpdateSubMenuDTO> subMenuDTO;

  UpdateMenuSubmenu({
    required this.menuId,
    required this.read,
    required this.write,
    required this.access,
    required this.subMenuDTO,
  });

  factory UpdateMenuSubmenu.fromJson(Map<String, dynamic> json) {
    return UpdateMenuSubmenu(
      menuId: json['menuId'] ?? 0,
      read: json['read'] ?? false,
      write: json['write'] ?? false,
      access: json['access'] ?? false,
      subMenuDTO:
          (json['subMenuDTO'] as List<dynamic>?)
              ?.map((e) => UpdateSubMenuDTO.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuId': menuId,
      'read': read,
      'write': write,
      'access': access,
      'subMenuDTO': subMenuDTO.map((e) => e.toJson()).toList(),
    };
  }
}

class UpdateSubMenuDTO {
  final int subMenuId;
  final bool read;
  final bool write;

  UpdateSubMenuDTO({
    required this.subMenuId,
    required this.read,
    required this.write,
  });

  factory UpdateSubMenuDTO.fromJson(Map<String, dynamic> json) {
    return UpdateSubMenuDTO(
      subMenuId: json['subMenuId'] ?? 0,
      read: json['read'] ?? false,
      write: json['write'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'subMenuId': subMenuId, 'read': read, 'write': write};
  }
}
