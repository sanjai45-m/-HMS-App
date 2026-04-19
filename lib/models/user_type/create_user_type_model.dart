import 'dart:convert';

class CreateUserTypeModel {
  final String role;
  final String description;
  final int organizationId;
  final List<AppMenu> appMenus;

  CreateUserTypeModel({
    required this.role,
    required this.description,
    required this.organizationId,
    required this.appMenus,
  });

  factory CreateUserTypeModel.fromJson(Map<String, dynamic> json) {
    return CreateUserTypeModel(
      role: json['role'] ?? '',
      description: json['description'] ?? '',
      organizationId: json['organizationId'] ?? 0,
      appMenus: (json['appMenus'] as List<dynamic>?)
          ?.map((e) => AppMenu.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'description': description,
      'organizationId': organizationId,
      'appMenus': appMenus.map((e) => e.toJson()).toList(),
    };
  }

  static CreateUserTypeModel fromJsonString(String str) =>
      CreateUserTypeModel.fromJson(json.decode(str));

  String toJsonString() => json.encode(toJson());
}

class AppMenu {
  final int appId;
  final List<MenuSubmenu> menuSubmenu;

  AppMenu({
    required this.appId,
    required this.menuSubmenu,
  });

  factory AppMenu.fromJson(Map<String, dynamic> json) {
    return AppMenu(
      appId: json['appId'] ?? 0,
      menuSubmenu: (json['menuSubmenu'] as List<dynamic>?)
          ?.map((e) => MenuSubmenu.fromJson(e))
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

class MenuSubmenu {
  final int menuId;
  final bool read;
  final bool write;
  final bool access;
  final List<SubMenuDTO> subMenuDTO;

  MenuSubmenu({
    required this.menuId,
    required this.read,
    required this.write,
    required this.access,
    required this.subMenuDTO,
  });

  factory MenuSubmenu.fromJson(Map<String, dynamic> json) {
    return MenuSubmenu(
      menuId: json['menuId'] ?? 0,
      read: json['read'] ?? false,
      write: json['write'] ?? false,
      access: json['access'] ?? false,
      subMenuDTO: (json['subMenuDTO'] as List<dynamic>?)
          ?.map((e) => SubMenuDTO.fromJson(e))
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

class SubMenuDTO {
  final int subMenuId;
  final bool read;
  final bool write;

  SubMenuDTO({
    required this.subMenuId,
    required this.read,
    required this.write,
  });

  factory SubMenuDTO.fromJson(Map<String, dynamic> json) {
    return SubMenuDTO(
      subMenuId: json['subMenuId'] ?? 0,
      read: json['read'] ?? false,
      write: json['write'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subMenuId': subMenuId,
      'read': read,
      'write': write,
    };
  }
}
