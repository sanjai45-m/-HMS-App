import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/menusubmenumodel/menu_submenu_list_model.dart';
import '../../models/organization/getall_organizations_model.dart';
import '../../models/user_type/getall_user_type_model.dart';
import '../../models/user_type/update_usertype_model.dart';
import '../../providers/organization/getall_organization_provider.dart';
import '../../providers/user_type/getall_usertypes_provider.dart';
import '../../providers/user_type/menu_submenu_list_provider.dart';
import '../../providers/user_type/update_usertype_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/new_label_fields.dart';

class UpdateRoleScreen extends StatefulWidget {
  final UserTypeModel userDetails;

  const UpdateRoleScreen({super.key, required this.userDetails});

  @override
  State<UpdateRoleScreen> createState() => _UpdateRoleScreenState();
}

class _UpdateRoleScreenState extends State<UpdateRoleScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _roleNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  OrganizationModel? _selectedOrganization;
  String? _selectedOrganizationId;
  bool _showOrganizationField = false;
  bool _assignAllPermissions = false;
  bool _userStatus = false;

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
    "ACCOUNTS": [
      "bankaccount",
      "otapayment",
      "accountbook",
      "cashbook",
      "daybook"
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
      "otarevenuereport",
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

    final Set<ActualMenuSubmenuModel> mappedItems = {};

    for (final staticMenu in _staticMenus) {
      final mappedNames = _manualMapping[staticMenu] ?? [];
      final List<ActualMenuSubmenuModel> matched = [];

      for (final name in mappedNames) {
        final maybeInt = int.tryParse(name);
        if (maybeInt != null) {
          final byId = backendById[maybeInt];
          if (byId != null) matched.add(byId);
          continue;
        }

        final normName = _normalizeForMatch(name);
        final found = normalizedBackendMap[normName];
        if (found != null && found.isNotEmpty) matched.addAll(found);
      }

      _mappedSubmenus[staticMenu] = matched;
    }

    for (final staticMenu in _staticMenus) {
      _permissionsFromProvider[staticMenu] = {};
      for (final submenu in _mappedSubmenus[staticMenu]!) {
        _permissionsFromProvider[staticMenu]![submenu.menuName] = {
          "Read": false,
          "Write": false,
        };
      }
    }

    // Apply existing user permissions
    for (final app in widget.userDetails.applications) {
      for (final sub in app.menuSubmenu) {
        final normalizedName = _normalizeForMatch(sub.menuName);
        for (final staticMenu in _staticMenus) {
          for (final submenu in _mappedSubmenus[staticMenu]!) {
            if (_normalizeForMatch(submenu.menuName) == normalizedName) {
              _permissionsFromProvider[staticMenu]?[submenu.menuName] = {
                "Read": sub.read,
                "Write": sub.write,
              };
            }
          }
        }
      }
    }

    // Initialize assignAllPermissions based on existing permissions
    _assignAllPermissions = _areAllPermissionsSelected(); // Add this line

    _initializedFromProvider = true;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    _roleNameController.text = widget.userDetails.role;
    _descriptionController.text = widget.userDetails.description;
    _selectedOrganizationId = widget.userDetails.organizationId.toString();
    _userStatus = widget.userDetails.status;

    Future.microtask(() async {
      final orgProvider = Provider.of<GetAllOrganizationsProvider>(
        context,
        listen: false,
      );

      final menuProvider = Provider.of<MenuSubmenuListProvider>(
        context,
        listen: false,
      );

      await orgProvider.fetchAllOrganizations();
      await menuProvider.fetchAllMenuSubmenu();

      if (!mounted) return;

      final org = orgProvider.organizations.firstWhere(
        (o) => o.organizationId == widget.userDetails.organizationId,
        orElse: () => orgProvider.organizations.first,
      );

      setState(() {
        _selectedOrganization = org;
      });
    });
  }

  String _normalizeForMatch(String s) {
    return s.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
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

  void _updateAssignAllToggle() {
    final allSelected = _areAllPermissionsSelected();
    if (_assignAllPermissions != allSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _assignAllPermissions = allSelected;
          });
        }
      });
    }
  }

  bool _areAllPermissionsSelected() {
    if (_permissionsFromProvider.isEmpty) return false;

    for (final section in _permissionsFromProvider.keys) {
      for (final sub in _permissionsFromProvider[section]!.keys) {
        final perms = _permissionsFromProvider[section]![sub]!;
        if (perms["Read"] != true || perms["Write"] != true) {
          return false;
        }
      }
    }

    return true;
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

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOrganization == null) {
      ToastService.showError(context, "Please select an organization");

      return;
    }
    if (_roleNameController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter role name.");
      return;
    }
    final menuProvider = Provider.of<MenuSubmenuListProvider>(
      context,
      listen: false,
    );

    final List<UpdateAppMenu> appMenus = [];

    for (final app in menuProvider.menuSubmenuList) {
      final List<UpdateMenuSubmenu> menuSubList = [];

      for (final sub in app.menuSubmenu) {
        final section = _staticMenus.firstWhere(
          (s) => _mappedSubmenus[s]!.any((m) => m.menuId == sub.menuId),
          orElse: () => "",
        );
        if (section.isEmpty) continue;

        final permission = _permissionsFromProvider[section]?[sub.menuName];
        if (permission == null) continue;

        menuSubList.add(
          UpdateMenuSubmenu(
            menuId: sub.menuId,
            read: permission["Read"] ?? false,
            write: permission["Write"] ?? false,
            access: permission["Read"] == true || permission["Write"] == true,
            subMenuDTO: [],
          ),
        );
      }
      appMenus.add(UpdateAppMenu(appId: app.appId, menuSubmenu: menuSubList));
    }

    final updateModel = UpdateUsertypeModel(
      userTypeId: widget.userDetails.userTypeId,
      role: _roleNameController.text.trim(),
      description: _descriptionController.text.trim(),
      status: _userStatus,
      organizationId: _selectedOrganization!.organizationId,
      appMenuList: appMenus,
    );

    final updateProvider = Provider.of<UpdateUsertypeProvider>(
      context,
      listen: false,
    );
    final success = await updateProvider.updateUserType(updateModel);

    if (success) {
      final getUserTypesProvider = Provider.of<GetAllUserTypesProvider>(
        context,
        listen: false,
      );
      await getUserTypesProvider.fetchAllUserTypes();

      ToastService.showSuccess(
        context,
        updateProvider.successMessage ?? "Role updated successfully",
      );

      Navigator.pop(context, true);
    } else {
      ToastService.showError(
        context,
        updateProvider.errorMessage ?? "Failed to update role",
      );
    }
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

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            appBar: GradientAppBar(
              title: "Update Role",
              onBack: () => Navigator.of(context).pop(),
            ),
            backgroundColor: Colors.white,
            bottomNavigationBar: Padding(
              padding: EdgeInsets.all(16.w),
              child: SizedBox(
                width: double.infinity,
                height: isTablet ? 29.h : 34.h,
                child: Consumer<UpdateUsertypeProvider>(
                  // Changed to UpdateUsertypeProvider
                  builder: (context, updateProvider, _) {
                    final canSave =
                        !updateProvider.isLoading &&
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
                      child: updateProvider.isLoading
                          ? SizedBox(
                              height: 16.h,
                              width: 16.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.h,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              "Update Role",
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
                                hint: "Select Organization",
                                value: _selectedOrganization,
                                items: validOrganizations,
                                isRequired: true,
                                getItemLabel: (s) => s.organizationName,
                                onChanged: (val) =>
                                    setState(() => _selectedOrganization = val),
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
                          SizedBox(height: 12.h),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Status",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Switch(
                                    value: _userStatus,
                                    onChanged: (value) {
                                      setState(() {
                                        _userStatus = value;
                                      });
                                    },
                                    activeTrackColor: const Color(0xFF2563EB),
                                    activeColor: const Color(0xFFFFFFFF),
                                    inactiveTrackColor: const Color(0xFFFDEAEA),
                                    inactiveThumbColor: const Color(0xFFEB5757),
                                    trackOutlineColor:
                                        MaterialStateProperty.all(
                                          Colors.transparent,
                                        ),
                                  ),
                                ),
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
                                                _updateAssignAllToggle();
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
                                                _updateAssignAllToggle();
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
                                                          _updateAssignAllToggle(); // Added this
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
                                                          _updateAssignAllToggle(); // Added this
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
