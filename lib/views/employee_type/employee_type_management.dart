import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/employeetype/employee_type_list_model.dart';
import '../../providers/employeetype/employee_type_list_provider.dart';
import '../../widgets/filterdropdown/filter_dropdown.dart';
import 'create_employee_type.dart';
import 'employee_type_details.dart';

class EmployeeTypeManagement extends StatefulWidget {
  const EmployeeTypeManagement({super.key});

  @override
  State<EmployeeTypeManagement> createState() => _EmployeeTypeManagementState();
}

class _EmployeeTypeManagementState extends State<EmployeeTypeManagement> {
  String _selectedStatusFilter = "By Status";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  final ScrollController _scrollController = ScrollController();
  String _currentStatusType = "all";
  String? _currentSortBy;
  bool? _isAscending;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<EmployeeTypeProvider>();
      provider.fetchEmployeeTypes(statusType: "all",context: context);
    });

    _scrollController.addListener(() {
      final provider = context.read<EmployeeTypeProvider>();
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        final provider = context.read<EmployeeTypeProvider>();
        if (_currentStatusType == "active" && !provider.isActiveLoading && provider.hasMoreActive) {
          provider.fetchEmployeeTypes(statusType: "active", loadMore: true,context: context);
        } else if (_currentStatusType == "inactive" && !provider.isInactiveLoading && provider.hasMoreInactive) {
          provider.fetchEmployeeTypes(statusType: "inactive", loadMore: true,context: context);
        } else if (_currentStatusType == "all" && !provider.isAllStatusLoading && provider.hasMoreAllStatus) {
          provider.fetchEmployeeTypes(statusType: "all", loadMore: true,context: context);
        }
      }

    });
    _loadPermissions();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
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
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      final provider = context.read<EmployeeTypeProvider>();
      provider.fetchEmployeeTypes(
        statusType: _currentStatusType,
        searchTerm: _searchController.text.trim(),context: context
      );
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
        final provider = context.read<EmployeeTypeProvider>();
        provider.fetchEmployeeTypes(statusType: "all",context: context);
      }
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("employeetype");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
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
          return Consumer<EmployeeTypeProvider>(
            builder: (context, provider, _) {
              List<EmployeeTypeItem> filteredEmployeeTypes;

              switch (_currentStatusType) {
                case "active":
                  filteredEmployeeTypes = provider.activeEmployeeTypes;
                  break;
                case "inactive":
                  filteredEmployeeTypes = provider.inactiveEmployeeTypes;
                  break;
                default:
                  filteredEmployeeTypes = provider.allStatusEmployeeTypes;
              }
              final isTablet = getDeviceType(MediaQuery.of(context).size) == DeviceScreenType.tablet;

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
                          onTap: () {
                            if (_isSearching) {
                              _searchController.clear();
                              final provider = context.read<EmployeeTypeProvider>();
                              provider.fetchEmployeeTypes(statusType: "all", context: context);
                              _toggleSearch();
                            } else {
                              NavigationHelper.navigateToMasterControl(context);
                            }
                          },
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
                                    height: isTablet ? 26.h : 28.h,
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
                                        hintText: "Search employee types...",
                                        hintStyle: TextStyle(
                                          color: Colors.white70,
                                          fontSize: isTablet ? 7.sp : 11.sp,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8.h,
                                        ),
                                        suffixIcon: _searchController
                                                .text.isNotEmpty
                                            ? GestureDetector(
                                                onTap: () {
                                                  _searchController.clear();
                                                  final provider = context.read<EmployeeTypeProvider>();
                                                  provider.fetchEmployeeTypes(statusType: "all", context: context);
                                                },
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                      bottom: 2.h),
                                                  child: Icon(
                                                    Icons.close,
                                                    color: Colors.white,
                                                    size: isTablet ? 10 : 18,
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                  )
                                : Text(
                                    "Employee Type Management",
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
                      onRefresh: () async {
                        provider.setAllStatusSorting(orderBy: "", order: "");
                        await provider.fetchEmployeeTypes(statusType: "all",context: context);
                      },
                      child: GestureDetector(
                        onTap: () {
                           if (_isSearching) {
                              _toggleSearch();
                               FocusScope.of(context).unfocus();
                            }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(color: Colors.white),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "Manage and organize different employee classifications",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () async {
                                          final result = await showSortBySheet(
                                            context,
                                            currentSortBy: _currentSortBy,
                                            currentAscending: _isAscending,
                                            isFilterApplied: _currentSortBy != null,
                                          );

                                          if (result != null && result['reset'] != true) {
                                            final sortBy = result['sortBy'] ?? "Employee Type";
                                            final ascending = result['ascending'] ?? true;

                                            setState(() {
                                              _currentSortBy = sortBy;
                                              _isAscending = ascending;
                                            });

                                            String orderBy = sortBy == "Employee Type" ? "employeetypename" : "createdDate";
                                            String order = ascending ? "asc" : "desc";

                                            final provider = context.read<EmployeeTypeProvider>();
                                            provider.setAllStatusSorting(orderBy: orderBy, order: order);

                                            await provider.fetchEmployeeTypes(statusType: _currentStatusType,context: context);
                                          } else if (result != null && result['reset'] == true) {
                                            setState(() {
                                              _currentSortBy = null;
                                              _isAscending = null;
                                            });

                                            final provider = context.read<EmployeeTypeProvider>();
                                            provider.setAllStatusSorting(orderBy: "", order: "");
                                            await provider.fetchEmployeeTypes(statusType: _currentStatusType,context: context);
                                          }
                                        },
                                        child: Container(
                                          height: isTablet ? 25.h : 28.h,
                                          width: isTablet ? 25.h : 28.h,
                                          decoration: BoxDecoration(
                                              color: const Color(0xffF9F9F9),
                                              borderRadius: BorderRadius.circular(6.r),
                                              border:  Border.all(
                                                color:  _currentSortBy != null
                                                    ? const Color(0xFF75985E) : const Color(0xffF4F4F6),
                                                width: 1.2,
                                              )
                                          ),
                                          child: Center(
                                            child: Image.asset(
                                              "assets/images/sort1.png",
                                              height: isTablet ? 10.h : 13.h,
                                              width: isTablet ? 10.h : 13.w,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 110.w,
                                        child: FilterDropdown(
                                          isTablet: isTablet,
                                          items: const ["All", "Active", "Inactive"],
                                          currentValue: _selectedStatusFilter,
                                          onChanged: (v) async {
                                            if (v == null) return;
                                            setState(() {
                                              _selectedStatusFilter = v;
                                              _currentStatusType = v.toLowerCase();
                                            });

                                            final provider = context.read<EmployeeTypeProvider>();
                                            await provider.fetchEmployeeTypes(statusType: _currentStatusType,context: context);
                                          },

                                          dropdownWidth: MediaQuery.of(context).size.width * 0.35,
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
                                child: Builder(builder: (context) {
                                  if (provider.isAllStatusLoading && filteredEmployeeTypes.isEmpty) {
                                    return const Center(child: CircularProgressIndicator());
                                  }

                                  if (provider.errorMessage != null) {
                                    return Center(
                                      child: Text(
                                        provider.errorMessage!,
                                        style: const TextStyle(color: Colors.red),
                                      ),
                                    );
                                  }

                                  if (filteredEmployeeTypes.isEmpty) {
                                    return _emptyStateWidget("No Employee Types Found");
                                  }

                                  return ListView.separated(
                                    controller: _scrollController,
                                    padding: EdgeInsets.only(top: 5.h, bottom: 80.h),
                                    itemCount: filteredEmployeeTypes.length +
                                        (provider.isAllStatusLoading ? 1 : 0),
                                    separatorBuilder: (_, __) => SizedBox(height: 5.h),
                                    itemBuilder: (context, index) {
                                      if (index == filteredEmployeeTypes.length) {
                                        return const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                        );
                                      }

                                      final item = filteredEmployeeTypes[index];
                                      bool showDate = true;

                                      if (index > 0) {
                                        final prevItem = filteredEmployeeTypes[index - 1];
                                        final prevDate = _parseDate(prevItem.createdDate);
                                        final currentDate = _parseDate(item.createdDate);

                                        if (prevDate != null &&
                                            currentDate != null &&
                                            prevDate.year == currentDate.year &&
                                            prevDate.month == currentDate.month &&
                                            prevDate.day == currentDate.day) {
                                          showDate = false;
                                        }
                                      }

                                      return _buildEmployeeTypeCard(showDate, item, isTablet);
                                    },
                                  );

                                }),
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
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x5975985E),
                                blurRadius: 30.0,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              final result = await pushFast(context, CreateEmployeeType(), ms: 100);
                              if (result == true) {
                                final provider = Provider.of<EmployeeTypeProvider>(context, listen: false);
                                provider.fetchEmployeeTypes(statusType: "all",context: context);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF567A3F),
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 10.w : 12.w,
                                vertical: isTablet ? 5.h : 8.h,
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
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.add,
                                    color: Color(0xFF75985E),
                                    size: isTablet ? 7.sp : 12.sp,
                                  ),
                                ),
                                SizedBox(width: isTablet ? 8.w : 8.w),
                                Text(
                                  "Add Employee Type",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
          );
        },
      ),
    );
  }

  Widget _buildEmployeeTypeCard(
      bool showDate,
      EmployeeTypeItem item,
      bool isTablet,
      ) {
    DateTime? date = _parseDate(item.createdDate);

    String formattedDate(DateTime? date) {
      if (date == null) return "N/A";
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    }
    return GestureDetector(
      onTap: () async {
        final result = await pushFast(context, EmployeeTypeDetailsScreen(employeeType: item,canEditAndDelete: _canCreate,), ms: 100);
        if (result == true) {
          final provider = Provider.of<EmployeeTypeProvider>(context, listen: false);
          provider.fetchEmployeeTypes(statusType: "all",context: context);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDate && date != null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/date.png",
                    height: isTablet ? 10.h :15.h,
                    color: const Color(0xFF6B6E7B),
                    width: isTablet ? 10.w :15.w,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    formattedDate(date),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B6E7B),
                      fontSize: isTablet ? 7.sp : 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFF4F4F6)),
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
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.employeeType,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        item.description.isEmpty ?  "No Description" : item.description,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: const Color(0xFF6B6E7B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 6.w,
                    vertical: isTablet ? 1.5.h : 2.h,
                  ),
                  decoration: BoxDecoration(
                    color: item.status
                        ? const Color(0xFFF4FFF1)
                        : const Color(0xFFFFF1F1),
                    borderRadius: BorderRadius.circular(4.r),
                    border: Border.all(
                      color: item.status
                          ? const Color(0xFFD7F2CD)
                          : const Color(0xFFF2CDCD),
                    ),
                  ),
                  child: Text(
                    item.status ? "Active" : "Inactive",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 9.sp,
                      color: item.status
                          ? const Color(0xFF1FA155)
                          : const Color(0xFFEB3B3B),
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  DateTime? _parseDate(String dateStr) {
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return null;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/employee_type.png',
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
              'You haven\'t created any employee types yet. Add types to organize your employees effectively',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xff606A77),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>?> showSortBySheet(
      BuildContext context, {
        String? currentSortBy,
        bool? currentAscending,
        bool isFilterApplied = false,
      }) async {
    String selectedSort = currentSortBy ?? 'Employee Type';
    bool isAscending = currentAscending ?? true;

    return await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            String getSortLabel(String title) {
              if (title == "Employee Type") {
                return isAscending ? "A to Z" : "Z to A";
              } else {
                return isAscending ?  "Old to New" : "New to Old";
              }
            }

            Widget buildSortOption(String title) {
              final isTablet = ScreenUtil().screenWidth > 600;
              bool isSelected = selectedSort == title;
              return InkWell(
                onTap: () {
                  setState(() {
                    if (selectedSort == title) {
                      isAscending = !isAscending;
                    } else {
                      selectedSort = title;
                      isAscending = true;
                    }
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
                  decoration: BoxDecoration(
                    border: isSelected
                        ? Border.all(color: const Color(0xff75985E), width:isTablet ? 0.7.sp:  1.5.w)
                        : null,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.baseTextStyle().copyWith(
                          fontSize:isTablet ? 8.sp: 13.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (isSelected)
                        Row(
                          children: [
                            Text(
                              getSortLabel(title),
                              style: AppTextStyles.baseTextStyle().copyWith(
                                fontSize:isTablet ? 8.sp: 13.sp,
                                color: const Color(0xff90929E),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              isAscending
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: const Color(0xff75985E),
                              size: 15.sp,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            }
            final isTablet = ScreenUtil().screenWidth > 600;
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                    "assets/images/sort1.png",
                                    height: isTablet ? 15.h : 20.h,
                                    width: isTablet ? 15.w : 20.w,

                                    fit: BoxFit.contain,
                                    color: Colors.black
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Sort By",
                                  style: AppTextStyles.baseTextStyle().copyWith(
                                    fontSize:isTablet ? 8.sp: 13.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pop(context, {'reset': true}),
                              child: Image.asset(
                                'assets/images/close.png',
                                width: 18.w,
                                height: 18.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),
                        buildSortOption("Employee Type"),
                        buildSortOption("Created Date"),
                        SizedBox(height: 7.h),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Selected Sorting",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  color: Colors.grey,
                                  fontSize:isTablet ? 8.sp: 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "$selectedSort (${getSortLabel(selectedSort)})",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  fontSize:isTablet ? 8.sp: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        SizedBox(
                            height:isTablet ? 29.h:  34.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:  isFilterApplied ? const Color(0xffE4E4E4) : const Color(0xff75985E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                elevation: 0,
                                padding: EdgeInsets.symmetric(horizontal: isTablet ? 28.w : 30.w),
                              ),
                              onPressed: () {
                                if (isFilterApplied) {
                                  Navigator.pop(context, {'reset': true});
                                } else {
                                  Navigator.pop(context, {
                                    'sortBy': selectedSort,
                                    'ascending': isAscending,
                                  });
                                }
                              },
                              child: Text(
                                isFilterApplied ? "Cancel Filter" : "Apply Filter",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: isFilterApplied ? Colors.black : Colors.white,
                                ),
                              ),
                            )

                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

}
