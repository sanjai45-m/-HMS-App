import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/views/rolemanagement/update_role_screen.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/user_type/getall_user_type_model.dart';
import '../../providers/user_type/getall_usertypes_provider.dart';
import '../../widgets/filterdropdown/filter_dropdown.dart';
import 'create_role_screen.dart';

class RoleManagementScreen extends StatefulWidget {
  const RoleManagementScreen({super.key});

  @override
  State<RoleManagementScreen> createState() => _RoleManagementScreenState();
}

class _RoleManagementScreenState extends State<RoleManagementScreen> {

  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  bool _initialFetchDone = false;
  late GetAllUserTypesProvider _provider;
  String _selectedStatusFilter = "All";
  String _selectedRoleFilter = "All";
  bool _canCreate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialFetchDone) {
      _initialFetchDone = true;
      _provider = Provider.of<GetAllUserTypesProvider>(context, listen: false);
      _fetchRoles();
    }
    _loadPermissions();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  Future<void> _fetchRoles() async {
    await _provider.fetchAllUserTypes();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("rolemanagement");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _onMoreSelected(UserTypeModel role, String value) {
    if (value == 'edit') {
    } else if (value == 'delete') {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete role'),
          content: Text('Delete ${role.role}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _fetchRoles();
              },
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _onAddRole() async {
    final result = await pushFast(context, const CreateRoleScreen(), ms: 100);
    if (result is Map && result["created"] == true) {
      await _fetchRoles();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
      
          return Consumer<GetAllUserTypesProvider>(
            builder: (context, provider, _) {
              final isLoading = provider.isLoading;
              final error = provider.errorMessage;
              final List<UserTypeModel> userTypes = provider.userTypes;
              final roleItems = <String>["All"];
              roleItems.addAll(userTypes.map((u) => u.role).toSet().toList());
      
      
              final filteredUserTypes = userTypes.where((role) {
                final searchTerm = _searchController.text.toLowerCase();
                if (searchTerm.isNotEmpty &&
                    !role.role.toLowerCase().contains(searchTerm)) {
                  return false;
                }
      
                if (_selectedRoleFilter != "All") {
                  final roleName = (role.role ?? '').trim();
                  if (roleName.toLowerCase() != _selectedRoleFilter.toLowerCase()) {
                    return false;
                  }
                }
      
                if (_selectedStatusFilter != "All") {
                  if (_selectedStatusFilter == "Active" && role.status != true) {
                    return false;
                  }
                  if (_selectedStatusFilter == "Inactive" && role.status != false) {
                    return false;
                  }
                }
      
                return true;
              }).toList();
      
      
              return  PopScope(
                canPop: false,
                onPopInvoked: (didPop) async {
                  if (!didPop) {
                    await handleBackAction(context, BackAction.pop);
                  }
                },
                child: Scaffold(
                  appBar: PreferredSize(
                    preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
      
                        ),
                      ),
                      padding: isTablet
                          ? EdgeInsets.only(
                              top: 45.h,
                              left: 12.w,
                              right: 12.w,
                              bottom: 5.h,
                            )
                          : EdgeInsets.only(
                              top: MediaQuery.of(context).padding.top + 10.h,
                              left: 16.w,
                              right: 16.w,
                              bottom: 10.h,
                            ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () =>NavigationHelper.navigateToMasterControl(context),
                            child: Image.asset(
                              'assets/images/white_back_button.png',
                              width: isTablet ? 20.w : 26.w,
                              height: isTablet ? 20.h : 26.h,
                              fit: BoxFit.contain,
                            ),
                          ),
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                              child: _isSearching
                                  ? Container(
                                      key: const ValueKey('search'),
                                      height: isTablet ? 28.h : 30.h,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: TextField(
                                        controller: _searchController,
                                        autofocus: true,
                                        cursorColor: Colors.white,
                                        textAlign: TextAlign.start,
                                        textAlignVertical: TextAlignVertical.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: "Search by username...",
                                          hintStyle: TextStyle(
                                            color: Colors.white70,
                                            fontSize: isTablet ? 8.sp : 13.sp,
                                          ),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                          suffixIcon:
                                              _searchController.text.isNotEmpty
                                              ? GestureDetector(
                                                  onTap: () {
                                                    _searchController.clear();
                                                  },
                                                  child: Icon(
                                                    Icons.close,
                                                    color: Colors.white,
                                                    size: isTablet ? 10.sp : 18,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      "Role Management",
                                      key: const ValueKey('title'),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                    ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isSearching = !_isSearching;
                                if (!_isSearching) {
                                  _searchController.clear();
                                }
                              });
                            },
                            child: Image.asset(
                              'assets/images/header_search.png',
                              width: isTablet ? 20.w : 26.w,
                              height: isTablet ? 20.h : 26.h,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  backgroundColor: Color(0xFFF4F5F4),
                  body: Stack(
                    children: [
                      RefreshIndicator(
                        onRefresh: _fetchRoles,
                        child: GestureDetector(
                          onTap: () {
                            if (_isSearching) {
                              setState(() {
                                _isSearching = false;
                                _searchController.clear();
                              });
                              FocusScope.of(context).unfocus();
                            }
                          },
                          behavior: HitTestBehavior.translucent,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(color: Colors.white),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Create and manage user roles with granular permissions",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: FilterDropdown(
                                            isTablet: isTablet,
                                            hint: "By Role",
                                            items: roleItems,
                                            currentValue: _selectedRoleFilter,
                                            onChanged: (val) {
                                              setState(
                                                () => _selectedRoleFilter = val,
                                              );
                                            },
                                          ),
                                        ),
                                        SizedBox(width: 4.w),
                                        Expanded(
                                          child: FilterDropdown(
                                            isTablet: isTablet,
                                            hint: "Status",
                                            items: ["All", "Active", "Inactive"],
                                            currentValue: _selectedStatusFilter,
                                            onChanged: (val) {
                                              setState(
                                                () => _selectedStatusFilter = val,
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                                  child: Builder(
                                    builder: (context) {
                                      if (isLoading && userTypes.isEmpty) {
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      }
      
                                      if (!isLoading &&
                                          error != null &&
                                          userTypes.isEmpty) {
                                        return Center(child: Text(error));
                                      }
      
                                      if (userTypes.isEmpty) {
                                        return _emptyStateWidget(
                                          "Time to Create Some Roles",
                                        );
                                      }
      
                                      if (filteredUserTypes.isEmpty) {
                                        return _emptyStateWidget(
                                          "Time to Create Some Roles",
                                        );
                                      }
      
                                      return ListView.separated(
                                        padding: EdgeInsets.only(
                                          top: 5.h,
                                          bottom: 100.h,
                                        ),
                                        itemCount: filteredUserTypes.length,
                                        separatorBuilder: (_, __) =>
                                            SizedBox(height: isTablet ? 5.h : 5.h),
                                        itemBuilder: (context, index) {
                                          final role = filteredUserTypes[index];
                                          return RoleCard(
                                            isTablet: isTablet,
                                            roleName: role.role,
                                            description: role.description,
                                            avatarUrl: null,
                                            isActive: role.status,
                                            onMoreSelected: (val) =>
                                                _onMoreSelected(role, val),
                                            role: role,
                                            canUpdate: _canCreate,
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Positioned(
                      //   bottom: isTablet ? 46.h : 42.h,
                      //   right: isTablet ? 38.w : 45.w,
                      //   child: FloatingActionButton(
                      //     onPressed: _onAddRole,
                      //     backgroundColor: const Color(0xFF75985E),
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(28.r),
                      //     ),
                      //     child: const Icon(Icons.add, color: Colors.white),
                      //   ),
                      // ),
                      if (_canCreate)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 30.h),
                          child: ElevatedButton(
                            onPressed: _onAddRole,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: isTablet ? 7.r : 8.r,
                                  child: Icon(
                                    Icons.add,
                                    color: Color(0xFF75985E),
                                    size: isTablet ? 12.sp : 12.sp,
                                  ),
                                  backgroundColor: Colors.white,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Add Role",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class RoleCard extends StatelessWidget {
  final bool isTablet;
  final String roleName;
  final String description;
  final String? avatarUrl;
  final bool isActive;
  final ValueChanged<String> onMoreSelected;
  final UserTypeModel role;
  final bool canUpdate;

  const RoleCard({
    super.key,
    required this.isTablet,
    required this.roleName,
    required this.description,
    this.avatarUrl,
    required this.isActive,
    required this.onMoreSelected,
    required this.role,
    required this.canUpdate,
  });
  Color get _statusBg => isActive == true
      ? const Color(0xFFF4FFF1)
      : const Color(0xFFFFF1F1);

  Color get _statusBorder => isActive == true
      ? const Color(0xFFD7F2CD)
      : const Color(0xFFF8C8C8);

  Color get _statusText => isActive == true
      ? const Color(0xFF1FA155)
      : const Color(0xFFD32F2F);
  @override
  Widget build(BuildContext context) {
    return

      GestureDetector(
        onTap: () async {
          if (!canUpdate) {
            return;
          }
          await pushFast(
            context, UpdateRoleScreen(userDetails: role),
            ms: 100,
          );
        },
        child: Container(
        padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: const Color(0xFFF4F4F6)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: isTablet ? 16.r : 22.r,
                  backgroundImage: avatarUrl != null
                      ? NetworkImage(avatarUrl!)
                      : const AssetImage('assets/images/role_user.png')
                            as ImageProvider,
                ),
                Container(
                  width: isTablet ? 8.w : 12.w,
                  height: isTablet ? 8.w : 12.w,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF39C24B) : Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.w),
                  ),
                ),
              ],
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal:isTablet ? 3.w :  6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5FF),
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(color: const Color(0xFFCDD8F2)),
                          ),
                          child: Text(
                            roleName,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: const Color(0xFF0E3285),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: _statusBg,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(color: _statusBorder, width: 1),
                          ),
                          child: Text(
                            isActive == true?'Active':'Inactive',
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              fontWeight: FontWeight.w600,
                              color: _statusText,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    description.isNotEmpty
                        ? description
                        : "",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF9D9D9D),
                    ),
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            ),
          ],
        ),
            ),
      );
  }
}

Widget _emptyStateWidget(String message) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/roles.png',
          width: isTablet ? 150.w : 200.w,
          height: isTablet ? 100.h : 150.h,
        ),
        SizedBox(height: 12.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.baseTextStyle().copyWith(
            fontSize: isTablet ? 8.sp : 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Define roles like "Receptionist," "Manager," or "Housekeeping" to control what users can see and do in the application.',
          textAlign: TextAlign.center,
          style: AppTextStyles.baseTextStyle().copyWith(
            fontSize: isTablet ? 7.sp : 14.sp,
            color: const Color(0xff606A77),
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}
