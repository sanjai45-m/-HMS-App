import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/menusubmenumodel/menu_submenu_list_model.dart';
import '../../models/organization/getall_organizations_model.dart';
import '../../models/user_type/create_user_type_model.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../providers/user_type/create_usertype_provider.dart';
import '../../providers/user_type/menu_submenu_list_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class CreateRoleScreen extends StatefulWidget {
  const CreateRoleScreen({super.key});

  @override
  State<CreateRoleScreen> createState() => _CreateRoleScreenState();
}

class _CreateRoleScreenState extends State<CreateRoleScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _roleNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  OrganizationModel? _selectedOrganization;
  String? _selectedOrganizationId;
  bool _showOrganizationField = false;
  bool _assignAllPermissions = false;

  final List<String> _staticMenus = [
    "RESERVATION",
    "ROOM DETAILS",
    "OTHERS",
    "ACCOUNTS",
    "ALL CONTROLS",
    "REPORTS",

  ];

  final Map<String, List<String>> _manualMapping = {
    "RESERVATION": [
      "reservation",
      "directwalkin",
      "checkin",
      "checkout",
      "completedreservation",
    ],
    "ROOM DETAILS": [
      "stayview",
      "roomrate",
      "roomavailability",
      "guestfeedback",
    ],
    "OTHERS": [
      "staffattendanceandpayroll",
      "restaurantorder",
      "housekeeping",
      "purchaseorder",
      "items",
      "employees",
      "expenses",
      "laundryservice",
      "laundryitems",
      "laundryvendor"
    ],
    "ACCOUNTS": [
      "bankaccount",
      "otapayment",
      "accountbook",
      "cashbook",
      "daybook"
     ],
    "ALL CONTROLS": [
      "usermanagement",
      "rolemanagement",
      "organization",
      "branch",
      "employeetype",
      "department",
      "amenities",
      "roomtype",
      "rooms",
      "servicecategory",
      "services",
      "addons",
      "packagecategory",
      "packages",
      "taxes",
      "expensescategory",
      "laundryproduct",
      "restaurant",
      "foodcategory",
      "food&beverages",
      "blogs",
      "webconfig",
      "laundryrequest",
      "agent",
      "vendor",
      "bankaccount",
      "otapayment",
      "accountbook",
      "dailyissueslog",
    ],
    "REPORTS": [
      "creditanddebit",
      "inhouseguestreport",
      "departurereport",
      "arrivalreport",
      "noshowreport",
      "cancelledreport",
      "completedreservationreport",
      "stockreport",
      "otarevenuereport"
       "otareport",
      "otabookingreport",
      "expenseandrevenuereport",
      "cashbookreport",
      "accountbookreport",
      "daybookreport"
    ],
  };

  Map<String, List<ActualMenuSubmenuModel>> _mappedSubmenus = {};
  Map<String, Map<String, Map<String, bool>>> _permissionsFromProvider = {};
  bool _initializedFromProvider = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<MenuSubmenuListProvider>(
        context,
        listen: false,
      ).fetchAllMenuSubmenu();
      Provider.of<GetAllOrganizationsProvider>(
        context,
        listen: false,
      ).fetchAllOrganizations();
    });
  }

  String _normalizeForMatch(String s) {
    return s.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
  }

  void _buildMappedSubmenusAndPermissions(List<AppMenuModel> appMenus) {
    _mappedSubmenus = {for (var m in _staticMenus) m: []};
    _permissionsFromProvider = {};

    final List<ActualMenuSubmenuModel> allBackendSubmenus = [];
    for (final app in appMenus) {
      allBackendSubmenus.addAll(app.menuSubmenu);
    }

    final Map<String, List<ActualMenuSubmenuModel>> normalizedBackendMap = {};
    final Map<int, ActualMenuSubmenuModel> backendById = {};
    for (final s in allBackendSubmenus) {
      final norm = _normalizeForMatch(s.menuName);
      normalizedBackendMap.putIfAbsent(norm, () => []).add(s);
      backendById[s.menuId] = s;
    }

    final Set<String> normalizedManualKeys = {};
    final Set<int> manualIds = {};
    _manualMapping.forEach((section, list) {
      for (final entry in list) {
        final maybeInt = int.tryParse(entry);
        if (maybeInt != null) {
          manualIds.add(maybeInt);
        } else {
          final n = _normalizeForMatch(entry);
          normalizedManualKeys.add(n);
        }
      }
    });

    final Set<ActualMenuSubmenuModel> mappedItems = {};

    for (final staticMenu in _staticMenus) {
      final mappedNames = _manualMapping[staticMenu] ?? [];
      final List<ActualMenuSubmenuModel> matched = [];

      for (final name in mappedNames) {
        final maybeInt = int.tryParse(name);
        if (maybeInt != null) {
          final byId = backendById[maybeInt];
          if (byId != null) {
            matched.add(byId);
            mappedItems.add(byId);
          } else {
            print(
              "manual mapping by id NOT found: $maybeInt for section $staticMenu",
            );
          }
          continue;
        }

        final normName = _normalizeForMatch(name);
        final found = normalizedBackendMap[normName];
        if (found != null && found.isNotEmpty) {
          matched.addAll(found);
          mappedItems.addAll(found);
        } else {
          print(
            "manual mapping by name NOT found: '$name' (norm: '$normName') for section $staticMenu",
          );
        }
      }

      _mappedSubmenus[staticMenu] = matched;
    }

    final List<ActualMenuSubmenuModel> unmappedBackend = allBackendSubmenus
        .where((e) => !mappedItems.contains(e))
        .toList();

    for (final staticMenu in _staticMenus) {
      _permissionsFromProvider[staticMenu] = {};
      for (final submenu in _mappedSubmenus[staticMenu]!) {
        _permissionsFromProvider[staticMenu]![submenu.menuName] = {
          "Read": submenu.read,
          "Write": submenu.write,
        };
      }
    }
    _initializedFromProvider = true;
    setState(() {});
  }

  MaterialStateProperty<Color?> checkboxFillColor(
    Color checkedColor,
    Color uncheckedColor,
  ) {
    return MaterialStateProperty.resolveWith((states) {
      if (states.contains(MaterialState.selected)) return checkedColor;
      return uncheckedColor;
    });
  }

  MaterialStateProperty<BorderSide?> checkboxBorder(
    Color checkedBorder,
    Color uncheckedBorder,
  ) {
    return MaterialStateProperty.resolveWith((states) {
      return BorderSide(
        color: states.contains(MaterialState.selected)
            ? checkedBorder
            : uncheckedBorder,
      );
    });
  }

  Widget _buildPermissionValidation() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (_initializedFromProvider && !_hasAtLeastOnePermission()) {
      return Container(
        margin: EdgeInsets.only(bottom: isTablet ? 8.h : 12.h),
        padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red,
              size: isTablet ? 12.w : 16.w,
            ),
            SizedBox(width: isTablet ? 6.w : 8.w),
            Expanded(
              child: Text(
                "Please assign at least one permission",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: isTablet ? 8.sp : 12.sp,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox.shrink();
  }

  bool _hasAtLeastOnePermission() {
    if (_permissionsFromProvider.isEmpty) return false;

    for (final section in _permissionsFromProvider.keys) {
      for (final sub in _permissionsFromProvider[section]!.keys) {
        final perms = _permissionsFromProvider[section]![sub]!;
        if (perms["Read"] == true || perms["Write"] == true) {
          return true;
        }
      }
    }

    return false;
  }

  void _toggleAllPermissions(bool value) {
    setState(() {
      _assignAllPermissions = value;
      if (_permissionsFromProvider.isEmpty) return;

      for (final s in _permissionsFromProvider.keys) {
        for (final sub in _permissionsFromProvider[s]!.keys) {
          _permissionsFromProvider[s]![sub]!["Read"] = value;
          _permissionsFromProvider[s]![sub]!["Write"] = value;
        }
      }
    });
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedOrganization == null) {
      ToastService.showError(context, "Please select Organization.");

      return;
    }

    if (_roleNameController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter role name.");
      return;
    }
    if (!_hasAtLeastOnePermission()) {
      ToastService.showError(context, "Please assign at least one permission.");
      return;
    }
    final List<AppMenu> appMenus = [];

    final menuProvider = Provider.of<MenuSubmenuListProvider>(
      context,
      listen: false,
    );
    final allAppMenus = menuProvider.menuSubmenuList;

    for (final appMenu in allAppMenus) {
      final List<MenuSubmenu> menuSubmenuList = [];

      for (final submenu in appMenu.menuSubmenu) {
        final sectionEntry = _permissionsFromProvider.entries.firstWhere(
          (entry) => entry.value.containsKey(submenu.menuName),
          orElse: () => MapEntry("", {}),
        );

        if (sectionEntry.key.isNotEmpty) {
          final perms = sectionEntry.value[submenu.menuName]!;
          final menuSubmenu = MenuSubmenu(
            menuId: submenu.menuId,
            read: perms["Read"] ?? false,
            write: perms["Write"] ?? false,
            access: (perms["Read"] ?? false) || (perms["Write"] ?? false),
            subMenuDTO: [],
          );
          menuSubmenuList.add(menuSubmenu);
        }
      }

      if (menuSubmenuList.isNotEmpty) {
        appMenus.add(
          AppMenu(appId: appMenu.appId, menuSubmenu: menuSubmenuList),
        );
      }
    }

    if (appMenus.isEmpty) {
      ToastService.showError(context, "Please assign at least one permission.");
      return;
    }

    final createModel = CreateUserTypeModel(
      role: _roleNameController.text.trim(),
      description: _descriptionController.text.trim(),
      organizationId: _selectedOrganization!.organizationId!,
      appMenus: appMenus,
    );

    final provider = Provider.of<CreateUserTypeProvider>(
      context,
      listen: false,
    );
    final success = await provider.createUserType(createModel);

    if (success) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? "Role created successfully.",
      );

      Navigator.pop(context, {"created": true, "model": createModel});
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? "Failed to create role.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            appBar: GradientAppBar(
              title: "Create Role",
              onBack: () => Navigator.of(context).pop(),
            ),
            backgroundColor: Colors.white,
            bottomNavigationBar: Padding(
              padding: EdgeInsets.all(16.w),
              child: SizedBox(
                width: double.infinity,
                height: isTablet ? 29.h : 34.h,
                child: Consumer<CreateUserTypeProvider>(
                  builder: (context, createProvider, _) {
                    final canSave =
                        !createProvider.isLoading &&
                        _selectedOrganization != null &&
                        _roleNameController.text.trim().isNotEmpty &&
                        _hasAtLeastOnePermission();

                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canSave
                            ? const Color(0xFF75985E)
                            : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            isTablet ? 5.r : 10.r,
                          ),
                        ),
                      ),
                      onPressed: canSave ? _onSave : null,
                      child: createProvider.isLoading
                          ? SizedBox(
                              height: 16.h,
                              width: 16.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.h,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              "Save Role",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),

            body: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Create and manage user roles with granular permissions",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      "BASIC INFORMATION",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 8.sp : 14.sp,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Color(0xFFEEEFEF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Consumer<GetAllOrganizationsProvider>(
                            builder: (context, provider, _) {
                              // Filter out organizations with empty names
                              final validOrganizations = provider.organizations
                                  .where((org) => org.status == true)
                                  .toList();
                              if (validOrganizations != null &&
                                  !validOrganizations.contains(
                                    _selectedOrganization,
                                  )) {
                                _selectedOrganization = null;
                              }

                              // Debug: Print organization count and names
                              if (validOrganizations.isNotEmpty) {
                                print(
                                  'UI: Found ${validOrganizations.length} valid organizations',
                                );
                                for (var org in validOrganizations.take(3)) {
                                  print(
                                    'UI: Organization - id: ${org.organizationId}, name: "${org.organizationName}"',
                                  );
                                }
                              } else {
                                print(
                                  'UI: No valid organizations found. Total: ${provider.organizations.length}',
                                );
                                if (provider.organizations.isNotEmpty) {
                                  print(
                                    'UI: First org name: "${provider.organizations.first.organizationName}"',
                                  );
                                }
                              }

                              return buildNewDropdown<OrganizationModel>(
                                label: "Organization",
                                hint: provider.isLoading
                                    ? "Loading..."
                                    : validOrganizations.isEmpty
                                    ? "No Organizations available"
                                    : "Select Organization",
                                value: _selectedOrganization,
                                items: validOrganizations,
                                isRequired: true,
                                getItemLabel: (s) {
                                  final name = s.organizationName;
                                  print(
                                    'UI: Getting label for Organization: "$name"',
                                  );
                                  return name;
                                },
                                onChanged: (val) {
                                  print(
                                    'UI: Organization selected: ${val?.organizationName}',
                                  );
                                  setState(() => _selectedOrganization = val);
                                },
                                validator: (val) => val == null
                                    ? "Please select Organization"
                                    : null,
                                showField: _showOrganizationField,
                                onTapToggle: () {
                                  setState(() {
                                    _showOrganizationField =
                                        !_showOrganizationField;
                                  });
                                },
                              );
                            },
                          ),

                          SizedBox(height: 12.h),
                          buildNewLabelField(
                            label: "Role Name",
                            hint: "Enter role",
                            controller: _roleNameController,
                            keyboardType: TextInputType.text,
                            isRequired: true,
                          ),
                          SizedBox(height: 12.h),
                          buildNewLabelField(
                            label: "Description",
                            hint: "Enter field",
                            isRequired: false,
                            controller: _descriptionController,
                            keyboardType: TextInputType.multiline,
                            maxLines: 3,
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Assign all permissions",
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                ),
                              ),
                              Switch(
                                value: _assignAllPermissions,
                                onChanged: _toggleAllPermissions,
                                activeColor: Colors.white,
                                activeTrackColor: Colors.teal,
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: Color(0xffE6F1F3),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      "ASSIGN PERMISSIONS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 8.sp : 14.sp,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _buildPermissionValidation(),

                    Consumer<MenuSubmenuListProvider>(
                      builder: (context, menuProvider, _) {
                        if (!menuProvider.isLoading &&
                            !_initializedFromProvider &&
                            menuProvider.menuSubmenuList.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            _buildMappedSubmenusAndPermissions(
                              menuProvider.menuSubmenuList,
                            );
                          });
                        }
                        return const SizedBox.shrink();
                      },
                    ),

                    ..._staticMenus.map((section) {
                      final submenus = _mappedSubmenus[section] ?? [];

                      return Container(
                        margin: EdgeInsets.only(bottom: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              tilePadding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 1.h,
                              ),
                              childrenPadding: EdgeInsets.zero,
                              backgroundColor: const Color(0xFFF9EED7),
                              collapsedBackgroundColor: const Color(0xFFF9EED7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              collapsedShape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,

                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      section,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Checkbox(
                                            value:
                                                _permissionsFromProvider[section]
                                                    ?.values
                                                    .every(
                                                      (perm) =>
                                                          perm["Read"] == true,
                                                    ) ??
                                                false,
                                            onChanged: (val) {
                                              setState(() {
                                                final newRead = val ?? false;
                                                _permissionsFromProvider[section]
                                                    ?.forEach((sub, perms) {
                                                      perms["Read"] = newRead;
                                                      if (!newRead) {
                                                        perms["Write"] = false;
                                                      }
                                                    });
                                              });
                                            },
                                            checkColor: Colors.white,
                                            fillColor: checkboxFillColor(
                                              Colors.teal,
                                              Colors.white,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          Text(
                                            "Read",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(width: 10.w),
                                      Row(
                                        children: [
                                          Checkbox(
                                            value:
                                                _permissionsFromProvider[section]
                                                    ?.values
                                                    .every(
                                                      (perm) =>
                                                          perm["Write"] == true,
                                                    ) ??
                                                false,
                                            onChanged: (val) {
                                              setState(() {
                                                final newWrite = val ?? false;
                                                _permissionsFromProvider[section]
                                                    ?.forEach((sub, perms) {
                                                      perms["Write"] = newWrite;
                                                      if (newWrite) {
                                                        perms["Read"] = true;
                                                      }
                                                    });
                                              });
                                            },
                                            checkColor: Colors.white,
                                            fillColor: checkboxFillColor(
                                              Colors.teal,
                                              Colors.white,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),

                                          Text(
                                            "Write",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              children: submenus.isEmpty
                                  ? [
                                      Container(
                                        color: Colors.white,
                                        padding: EdgeInsets.all(8.w),
                                        child: Text(
                                          "No submenus mapped.",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                          ),
                                        ),
                                      ),
                                    ]
                                  : submenus.map((sub) {
                                      final current =
                                          _permissionsFromProvider[section]?[sub
                                              .menuName];
                                      final readValue =
                                          current?["Read"] ?? false;
                                      final writeValue =
                                          current?["Write"] ?? false;

                                      return Container(
                                        color: Colors.white,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 4.h,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                sub.menuName,
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                ),
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Row(
                                                  children: [
                                                    Checkbox(
                                                      value: readValue,
                                                      onChanged: (val) {
                                                        setState(() {
                                                          final newRead =
                                                              val ?? false;
                                                          _permissionsFromProvider[section]![sub
                                                                  .menuName]!["Read"] =
                                                              newRead;
                                                          if (!newRead) {
                                                            _permissionsFromProvider[section]![sub
                                                                    .menuName]!["Write"] =
                                                                false;
                                                          }
                                                        });
                                                      },
                                                      checkColor: Colors.white,
                                                      fillColor:
                                                          checkboxFillColor(
                                                            Colors.teal,
                                                            Colors.white,
                                                          ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              4,
                                                            ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Read",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(width: 10.w),
                                                Row(
                                                  children: [
                                                    Checkbox(
                                                      value: writeValue,
                                                      onChanged: (val) {
                                                        setState(() {
                                                          final newWrite =
                                                              val ?? false;
                                                          _permissionsFromProvider[section]![sub
                                                                  .menuName]!["Write"] =
                                                              newWrite;
                                                          if (newWrite) {
                                                            _permissionsFromProvider[section]![sub
                                                                    .menuName]!["Read"] =
                                                                true;
                                                          }
                                                        });
                                                      },
                                                      checkColor: Colors.white,
                                                      fillColor:
                                                          checkboxFillColor(
                                                            Colors.teal,
                                                            Colors.white,
                                                          ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              4,
                                                            ),
                                                      ),
                                                    ),

                                                    Text(
                                                      "Write",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
