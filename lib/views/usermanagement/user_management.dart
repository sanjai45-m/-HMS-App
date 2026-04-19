import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/usermanagement/update_user_screen.dart';
import 'package:hms_backoffice/views/usermanagement/user_details_screen/user_details_screen_ui.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/calendar_widget.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/user/getalluser_model.dart';
import '../../providers/user/getall_users_provider.dart';
import '../../widgets/filterdropdown/filter_dropdown.dart';
import 'create_user.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _selectedStatusFilter = "All Status";
  String _selectedRoleFilter = "All Roles";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GetAllUsersProvider>(context, listen: false).fetchAvailableRoles(context);
      _fetchUsers();
    });
    _setupSearchListener();
    _loadPermissions();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    final provider = Provider.of<GetAllUsersProvider>(context, listen: false);
    bool? statusFilter;
    if (_selectedStatusFilter == "Active") {
      statusFilter = true;
    } else if (_selectedStatusFilter == "Inactive") {
      statusFilter = false;
    }

    int? roleId;
    if (_selectedRoleFilter != "All Roles") {
      print('=== ROLE FILTER DEBUG ===');
      print('Selected Role Filter: $_selectedRoleFilter');

      roleId = provider.getRoleIdFromName(_selectedRoleFilter);
      print('Mapped Role ID: $roleId');

      for (final user in provider.users) {
        print(' - ${user.role} (ID: ${user.roleId})');
      }
    }

    String searchTerm = _isSearching && _searchController.text.isNotEmpty
        ? _searchController.text
        : '';

    print('=== FETCH USERS PARAMS ===');
    print('Role ID: $roleId');
    print('Status: $statusFilter');
    print('Search Term: $searchTerm');

    await provider.fetchAllUsers(
      searchTerm: searchTerm,
      roleId: roleId,
      status: statusFilter,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

     // final uniqueRoles = _getUniqueRoles(provider.users);
      bool needsUpdate = false;

      // if (_selectedRoleFilter != "All Roles" &&
      //     !uniqueRoles.contains(_selectedRoleFilter)) {
      //   _selectedRoleFilter = "All Roles";
      //   needsUpdate = true;
      // }

      if (_selectedStatusFilter != "All Status" && provider.users.isEmpty) {
        _selectedStatusFilter = "All Status";
        needsUpdate = true;
      }

      if (needsUpdate) {
        setState(() {});
      }
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("usermanagement");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return ListView.separated(
      padding: EdgeInsets.only(top: 8.h, bottom: 80.h),
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: isTablet ? 5.h : 10.h),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFF4F4F6)),
            ),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 30.r : 36.r,
                  width: isTablet ? 30.r : 36.r,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: isTablet ? 8.h : 12.h,
                        width: double.infinity,
                        color: Colors.white,
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        height: isTablet ? 8.h : 10.h,
                        width: 150.w,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  height: isTablet ? 16.h : 20.h,
                  width: isTablet ? 40.w : 60.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String error) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 50.sp, color: Colors.red),
              SizedBox(height: 16.h),
              Text(
                'Error Loading Users',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp, color: Colors.grey[600]),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _fetchUsers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF75985E),
                ),
                child: Text('Try Again', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceSearch();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchUsers();
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchFocusNode.unfocus();
        _searchController.clear();
        _fetchUsers();
      }
    });
  }

  Future<void> _navigateToCreateUser() async {
    if (_isSearching) {
      _searchFocusNode.unfocus();
    }
    final newUser = await pushFast(context, CreateUserScreen(), ms: 100);
    if (newUser != null) {
      _fetchUsers();
    }
  }

  void _onMoreSelected(UserModel user, String value) {
    if (value == 'edit') {
      pushFast(context, UpdateUserScreen(user: user), ms: 100);
    }
  }

  List<String> _getUniqueRoles(List<UserModel> users) {
    final roles = <String>{'All Roles'};


    for (final user in users) {
      if (user.role.isNotEmpty) {
        final trimmedRole = user.role.trim();
        if (trimmedRole.isNotEmpty) {
          roles.add(trimmedRole);
        }
      }
    }

    // Convert to list and sort
    final roleList = roles.toList();
    roleList.sort();


    print('=== UNIQUE ROLES DEBUG ===');
    print('Total unique roles: ${roleList.length}');
    for (int i = 0; i < roleList.length; i++) {
      print('$i: "${roleList[i]}"');
    }

    return roleList;
  }



  List<String> _getValidRoles(List<UserModel> users) {
    final provider = Provider.of<GetAllUsersProvider>(context, listen: false);

    final roles = <String>{'All Roles'};

    if (provider.availableRoles.isNotEmpty) {
      for (var role in provider.availableRoles) {
        if (role.role.isNotEmpty) {
          roles.add(role.role.trim());
        }
      }
    } else {
      for (final user in users) {
        if (user.role.isNotEmpty) {
          roles.add(user.role.trim());
        }
      }
    }

    final roleList = roles.toList();
    roleList.sort();


    return roleList;
  }
  List<UserModel> _getFilteredUsers(List<UserModel> allUsers) {
    return allUsers;
  }

  void _applySorting(String? orderBy, String? order) {
    if (orderBy != null && order != null) {
      final provider = Provider.of<GetAllUsersProvider>(context, listen: false);

      // Convert UI filters to API parameters
      bool? statusFilter;
      if (_selectedStatusFilter == "Active") {
        statusFilter = true;
      } else if (_selectedStatusFilter == "Inactive") {
        statusFilter = false;
      }

      int? roleId;
      if (_selectedRoleFilter != "All Roles") {
        roleId = provider.getRoleIdFromName(_selectedRoleFilter);
      }

      String searchTerm = _isSearching && _searchController.text.isNotEmpty
          ? _searchController.text
          : '';

      provider.fetchAllUsers(
        searchTerm: searchTerm,
        orderBy: orderBy,
        order: order,
        roleId: roleId,
        status: statusFilter,
      );
    }
    Navigator.pop(context);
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
          final provider = Provider.of<GetAllUsersProvider>(context);
          final allUsers = provider.users;
          final isLoading = provider.isLoading;
          final error = provider.errorMessage;

          final filteredUsers = _getFilteredUsers(allUsers);
          final uniqueRoles = provider.getUniqueRoles();

          final  groupedusers = {};

            for (var user in filteredUsers) {
              final dateKey =
              DateFormat('dd MMM yyyy').format(DateTime.parse(user.createdDate));

              groupedusers.putIfAbsent(dateKey, () => []);
              groupedusers[dateKey]!.add(user);
            }

          final groupedDates = groupedusers.keys.toList();



          return Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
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
                      onTap: () => NavigationHelper.navigateToMasterControl(context),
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
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            autofocus: true,
                            cursorColor: Colors.white,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: "Search here...",
                              hintStyle: TextStyle(
                                color: Colors.white70,
                                fontSize: isTablet ? 8.sp : 13.sp,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 8.h,
                              ),
                              suffixIcon:
                              _searchController.text.isNotEmpty
                                  ? GestureDetector(
                                onTap: () {
                                  _searchController.clear();
                                },
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: isTablet ? 10 : 18,
                                ),
                              )
                                  : null,
                            ),
                          ),
                        )
                            : Text(
                          "Users",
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
                      onTap: _toggleSearch,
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
                  onRefresh: _fetchUsers,
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric( horizontal: 10.w,    vertical: isTablet
                              ? 8.h : 10.h,),
                          decoration: BoxDecoration(color: Colors.white),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Create and manage user roles with granular permissions",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _showSortBottomSheet,
                                    child: Image.asset(
                                      "assets/images/filter_img.png",
                                      height:isTablet ? 20.h :  30.h,
                                      width:isTablet ? 20.w :  30.w,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilterDropdown(
                                      isTablet: isTablet,
                                      items: uniqueRoles,
                                      currentValue: _selectedRoleFilter,
                                      onChanged: (val) {
                                        if(val !=null){
                                          setState(() {
                                            _selectedRoleFilter = val;
                                          });
                                        }
                                        _fetchUsers();
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: FilterDropdown(
                                      isTablet: isTablet,
                                      items: const [
                                        "All Status",
                                        "Active",
                                        "Inactive",
                                      ],
                                      currentValue: _selectedStatusFilter,
                                      onChanged: (val) {
                                        setState(
                                              () => _selectedStatusFilter = val,
                                        );
                                        _fetchUsers();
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
                                if (isLoading && filteredUsers.isEmpty) {
                                  return ListView.separated(
                                    padding: EdgeInsets.only(
                                      top: 8.h,
                                      bottom: 80.h,
                                    ),
                                    itemCount: 6,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: isTablet ? 5.h : 10.h),
                                    itemBuilder: (context, index) {
                                      return Shimmer.fromColors(
                                        baseColor: Colors.grey.shade300,
                                        highlightColor: Colors.grey.shade100,
                                        child: Container(
                                          padding: EdgeInsets.all(
                                            isTablet ? 8.w : 12.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFF4F4F6),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: isTablet ? 30.r : 36.r,
                                                width: isTablet ? 30.r : 36.r,
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Container(
                                                      height: isTablet
                                                          ? 8.h
                                                          : 12.h,
                                                      width: double.infinity,
                                                      color: Colors.white,
                                                    ),
                                                    SizedBox(height: 6.h),
                                                    Container(
                                                      height: isTablet
                                                          ? 8.h
                                                          : 10.h,
                                                      width: 150.w,
                                                      color: Colors.white,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Container(
                                                height: isTablet ? 16.h : 20.h,
                                                width: isTablet ? 40.w : 60.w,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                  BorderRadius.circular(5.r),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              Container(
                                                height: isTablet ? 20.sp : 35.sp,
                                                width: isTablet ? 20.sp : 35.sp,
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                  BorderRadius.circular(5.r),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }

                                if (!isLoading &&
                                    error != null &&
                                    filteredUsers.isEmpty) {
                                  return Center(child: Text(error));
                                }

                                if (filteredUsers.isEmpty) {
                                  return _emptyStateWidget(
                                    _isSearching
                                        ? "No users found for '${_searchController.text}'"
                                        : "No User Accounts Have Been Created",
                                  );
                                }

                                return ListView.separated(
                                  padding: EdgeInsets.only(
                                    top: 2.h,
                                    bottom: 80.h,
                                  ),
                                  itemCount: groupedDates.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: isTablet ? 5.h : 5.h),
                                  itemBuilder: (context, index) {
                                    final dateKey = groupedDates[index];
                                    final users = groupedusers[dateKey];

                                    return Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [

                                        calendarwidget(dateKey),
                                      SizedBox(height: 10.h,),

                                      ...users.map((user)=>
                                      GestureDetector(
                                          onTap: () => pushFast(
                                            context,
                                            UserDetailsScreen(user: user,canEditAndDelete: _canCreate,), ms: 100,),
                                          child: Container(
                                            padding: EdgeInsets.all(
                                              isTablet ? 8.w : 12.w,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(
                                                5.r,
                                              ),
                                              border: Border.all(
                                                color: const Color(0xFFF4F4F6),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.grey.withOpacity(0.1),
                                                  spreadRadius: 1,
                                                  blurRadius: 3,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: isTablet ? 15.r : 18.r,
                                                  backgroundImage:
                                                  user.image != null &&
                                                      user.image!.isNotEmpty
                                                      ? NetworkImage(
                                                    "${BaseUrl.imageUrl}${user.image!}",
                                                  )
                                                      : const AssetImage(
                                                    'assets/images/profile_imgg.png',
                                                  )
                                                  as ImageProvider,
                                                  backgroundColor: Colors.grey[200],
                                                ),
                                                SizedBox(width: 12.w),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        user.userName,
                                                        style: TextStyle(
                                                          fontSize: isTablet
                                                              ? 7.sp
                                                              : 12.sp,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                      SizedBox(height: 2.h),
                                                      Row(
                                                        children: [
                                                          Image.asset(
                                                            "assets/images/role_manage.png",
                                                            height:isTablet ? 12.h :  16.h,
                                                            width:isTablet ? 12.w :  16.w,
                                                          ),
                                                          SizedBox(width: 5),
                                                          Row(
                                                            children: [
                                                              Text(
                                                                "Role :",
                                                                style: TextStyle(
                                                                  fontSize: isTablet
                                                                      ? 8.sp
                                                                      : 11.sp,
                                                                  color: const Color(
                                                                    0xFF6B6E7B,
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(width: 5.w),
                                                              Text(
                                                                user.role,
                                                                style: TextStyle(
                                                                  fontWeight:
                                                                  FontWeight.bold,
                                                                  fontSize: isTablet
                                                                      ? 7.sp
                                                                      : 11.sp,
                                                                  color: const Color(
                                                                    0xFF9D9D9D,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),

                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 7.w,
                                                    vertical: isTablet ? 1.h : 2.h,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: user.status
                                                        ? const Color(
                                                      0xFFE6F5E3,
                                                    )
                                                        : const Color(
                                                      0xFFFDE9E9,
                                                    ),
                                                    borderRadius:
                                                    BorderRadius.circular(5.r),
                                                    border: Border.all(
                                                      color: user.status
                                                          ? const Color(
                                                        0xFFB4DDB8,
                                                      )
                                                          : const Color(
                                                        0xFFF4C5C5,
                                                      ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    user.status
                                                        ? "Active"
                                                        : "Inactive",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 7.sp
                                                          : 9.sp,
                                                      color: user.status
                                                          ? const Color(
                                                        0xFF1E8D44,
                                                      )
                                                          : const Color(
                                                        0xFFD92D20,
                                                      ),
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                // SizedBox(width: 8.w),
                                                // Container(
                                                //   height: isTablet ? 20.sp : 25.sp,
                                                //   width: isTablet ? 20.sp : 22.sp,
                                                //   decoration: BoxDecoration(
                                                //     border: Border.all(
                                                //       color: const Color(0xFFF4F4F6),
                                                //     ),
                                                //     borderRadius:
                                                //         BorderRadius.circular(5.r),
                                                //   ),
                                                //   child: PopupMenuButton<String>(
                                                //     padding: EdgeInsets.zero,
                                                //     iconSize: isTablet
                                                //         ? 14.sp
                                                //         : 20.sp,
                                                //     color: Colors.white,
                                                //     onSelected: (val) =>
                                                //         _onMoreSelected(user, val),
                                                //     itemBuilder: (ctx) => [
                                                //       PopupMenuItem<String>(
                                                //         value: 'edit',
                                                //         height: isTablet
                                                //             ? 36.h
                                                //             : 24.h,
                                                //         padding: EdgeInsets.symmetric(
                                                //           horizontal: 1.w,
                                                //           vertical: 0,
                                                //         ),
                                                //         child: Container(
                                                //           constraints:
                                                //               const BoxConstraints(
                                                //                 minWidth: 0,
                                                //               ),
                                                //           child: Align(
                                                //             alignment:
                                                //                 Alignment.center,
                                                //             child: Text(
                                                //               'Edit',
                                                //               style: TextStyle(
                                                //                 fontSize: isTablet
                                                //                     ? 12.sp
                                                //                     : 14.sp,
                                                //                 height: 1.0,
                                                //               ),
                                                //             ),
                                                //           ),
                                                //         ),
                                                //       ),
                                                //     ],
                                                //     icon: Center(
                                                //       child: Icon(
                                                //         Icons.more_vert,
                                                //         color: const Color(
                                                //           0xFF667085,
                                                //         ),
                                                //         size: isTablet
                                                //             ? 14.sp
                                                //             : 20.sp,
                                                //       ),
                                                //     ),
                                                //   ),
                                                // ),
                                              ],
                                            ),
                                          ),
                                        ))
                                      ],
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
                if (_canCreate)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 30.h),
                    child: ElevatedButton(
                      onPressed: _navigateToCreateUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF75985E),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical:isTablet ? 5.h :  8.h,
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
                            "Add user",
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
          );
        },
      ),
    );
  }

  void _showSortBottomSheet() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String? selectedOrderBy;
        String? selectedOrder;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: isTablet ? -35.h : -55.h,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: isTablet ? 30.w : 45.w,
                      height: isTablet ? 30.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 12.sp : 16.sp,
                          weight: 700,
                        ),
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: Container(
                    width: 402.w,
                    height: isTablet ? 165.h : 250.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 12.w : 18.w,
                      vertical: isTablet ? 8.h : 15.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(13.r),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/images/filtericon.png',
                                    width: isTablet ? 10.w : 18.w,
                                    height: isTablet ? 10.h : 18.h,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    "Sort By",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Icon(Icons.close),
                              ),
                            ],
                          ),

                          SizedBox(height: isTablet ? 12.h : 26.h),

                          // Name Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'itemName';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: isTablet ? 26.h : 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'itemName'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: Text(
                                      "Name",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'itemName' &&
                                            selectedOrder == 'desc'
                                            ? "Z to A"
                                            : "A to Z",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'itemName' &&
                                            selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 8.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 1.h),

                          // Quantity Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'openingStock';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(

                              width: 370.w,
                              height: isTablet ? 26.h : 35.h,
                              padding: EdgeInsets.only(left: 10.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'openingStock'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    "Role",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: const Color(0xFF121319),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'openingStock' &&
                                            selectedOrder == 'desc'
                                            ? "High to Low"
                                            : "Low to High",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'openingStock' &&
                                            selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 8.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 1.h),

                          // Created Date Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'createdDate';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: isTablet ? 26.h : 35.h,
                              padding: EdgeInsets.only(left: 10.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'createdDate'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    "Created Date",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: const Color(0xFF121319),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'createdDate' &&
                                            selectedOrder == 'desc'
                                            ? "New to Old"
                                            : "Old to New",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'createdDate' &&
                                            selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 8.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                    ],
                                  ),

                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: isTablet ? 10.h : 18.h),

                          Container(
                            width: double.infinity,
                            height: 1.5.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12.withOpacity(0.15),
                                  blurRadius: 5,
                                  offset: const Offset(0, -2),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: isTablet ? 8.h : 12.h),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    selectedOrderBy == 'itemName'
                                        ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                        : selectedOrderBy ==
                                        'openingStock'
                                        ? "Role ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                        : selectedOrderBy ==
                                        'createdDate'? "Created Date ${selectedOrder == 'asc' ? 'Old to New' : 'New to Old'}":"",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  String? apiOrderBy;
                                  if (selectedOrderBy == 'itemName') {
                                    apiOrderBy = 'userName';
                                  } else if (selectedOrderBy == 'openingStock') {
                                    apiOrderBy = 'role';
                                  } else if (selectedOrderBy == 'createdDate') {
                                    apiOrderBy = 'createdDate';
                                  }

                                  _applySorting(apiOrderBy, selectedOrder);
                                },
                                child: Container(
                                  width: isTablet ? 60.w : 105.w,
                                  height: isTablet ? 20.h : 30.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF75985E),
                                    borderRadius: BorderRadius.circular(5.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF75985E,
                                        ).withOpacity(0.35),
                                        blurRadius: 30,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Apply",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/users.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 100.h : 150.h,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Manage application access by creating user profiles. Ensure you have configured roles before adding your first user.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                color: const Color(0xff606A77),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
