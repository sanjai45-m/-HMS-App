class AppMenuResponse {
  final List<AppMenuModel> appMenu;

  AppMenuResponse({required this.appMenu});

  factory AppMenuResponse.fromJson(Map<String, dynamic> json) {
    return AppMenuResponse(
      appMenu: (json['appMenu'] as List)
          .map((item) => AppMenuModel.fromJson(item))
          .toList(),
    );
  }
}

class AppMenuModel {
  final int appId;
  final String appName;
  final List<ActualMenuSubmenuModel> menuSubmenu;

  AppMenuModel({
    required this.appId,
    required this.appName,
    required this.menuSubmenu,
  });

  factory AppMenuModel.fromJson(Map<String, dynamic> json) {
    return AppMenuModel(
      appId: json['appId'],
      appName: json['appName'],
      menuSubmenu: (json['menuSubmenu'] as List)
          .map((item) => ActualMenuSubmenuModel.fromJson(item))
          .toList(),
    );
  }
}

class ActualMenuSubmenuModel {
  final int menuId;
  final String menuName;
  final String? description;
  final bool read;
  final bool write;
  final bool access;

  ActualMenuSubmenuModel({
    required this.menuId,
    required this.menuName,
    this.description,
    required this.read,
    required this.write,
    required this.access,
  });

  factory ActualMenuSubmenuModel.fromJson(Map<String, dynamic> json) {
    return ActualMenuSubmenuModel(
      menuId: json['menuId'],
      menuName: json['menuName'],
      description: json['description'],
      read: json['read'],
      write: json['write'],
      access: json['access'],
    );
  }
}
