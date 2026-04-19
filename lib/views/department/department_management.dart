import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/department/getall_department_model.dart';
import '../../providers/department/getall_departments_Provider.dart';
import '../../widgets/custom/filter_dropdowns.dart';
import 'add_department_screen.dart';
import 'department_detail_screen.dart';

class DepartmentManagementScreen extends StatefulWidget {
  const DepartmentManagementScreen({super.key});

  @override
  State<DepartmentManagementScreen> createState() =>
      _DepartmentManagementScreenState();
}

class _DepartmentManagementScreenState
    extends State<DepartmentManagementScreen> {
  String? _selectedDepartment;
  String? _selectedStatus;
  bool _showSearch = false;
  bool _isImageLoaded = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  String? _selectedOrderBy;
  String? _selectedOrder;
  bool _canCreate = false;


  List<String> _departmentOptions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GetAllDepartmentsProvider>().fetchDepartments(
        context: context,

      );

      context.read<GetAllDepartmentsProvider>().clearData();

      _updateDepartmentOptions();
      precacheImage(
        const AssetImage('assets/images/empty_department.png'),
        context,
      ).then((_) {
        if (mounted) setState(() => _isImageLoaded = true);
      });
    });
    _loadPermissions();
  }

  void _updateDepartmentOptions() async {
    try {
      final provider = context.read<GetAllDepartmentsProvider>();
      final allDepartments = await provider.fetchAllDepartmentsForDropdown();

      final optionsSet = <String>{'All Departments'};
      for (final dept in allDepartments) {
        if (dept.department != null && dept.department!.isNotEmpty) {
          optionsSet.add(dept.department!);
        }
      }

      final options = optionsSet.toList();
      options.sort((a, b) {
        if (a == 'All Departments') return -1;
        if (b == 'All Departments') return 1;
        return a.compareTo(b);
      });

      if (mounted) {
        setState(() {
          _departmentOptions = options;
        });
      }
    } catch (e) {
      final provider = context.read<GetAllDepartmentsProvider>();
      final departments = provider.departments;
      final options = departments.map((dept) => dept.department!).toList();
      options.sort();

      if (mounted) {
        setState(() {
          _departmentOptions = ['All Departments', ...options];
        });
      }
    }
  }
  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("department");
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
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    context
        .read<GetAllDepartmentsProvider>()
        .searchDepartments(query, context: context)
        .then((_) {
          _updateDepartmentOptions();
        });
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<GetAllDepartmentsProvider>().clearFilters().then((_) {
      _updateDepartmentOptions();
    });
    if (mounted) {
      setState(() {
        _selectedDepartment = null;
        _selectedStatus = null;
        _selectedOrderBy = null;
        _selectedOrder = null;
      });
    }
  }

  void _applyDepartmentFilter(String? value) {
    setState(() => _selectedDepartment = value);
    final provider = context.read<GetAllDepartmentsProvider>();

    if (value == null || value == 'All Departments') {
      provider.applyDepartmentFilter(null, context: context);
    } else {
      _applyFilterByDepartmentName(value);
    }
  }

  void _applyFilterByDepartmentName(String departmentName) async {
    final provider = context.read<GetAllDepartmentsProvider>();
    final allDepartments = await provider.fetchAllDepartmentsForDropdown();

    final selectedDept = allDepartments.firstWhere(
          (dept) => dept.department == departmentName,
      orElse: () => Department(
        department: '',
        description: '',
        status: true,
        departmentId: 0,
        branchId: 0,
        branchName: '',
      ),
    );

    if (selectedDept.departmentId != null) {
      provider.applyDepartmentFilter(
        selectedDept.departmentId,
        context: context,
      );
    }
  }
  void _applyStatusFilter(String? value) {
    setState(() => _selectedStatus = value);
    final provider = context.read<GetAllDepartmentsProvider>();

    if (value == 'All') {
      provider.applyStatusFilter(null, context: context);
    } else if (value == 'Active') {
      provider.applyStatusFilter(true, context: context);
    } else if (value == 'Inactive') {
      provider.applyStatusFilter(false, context: context);
    }
  }

  void _applySorting() {
    if (_selectedOrderBy != null) {
      final order = _selectedOrder ?? 'desc';
      context
          .read<GetAllDepartmentsProvider>()
          .applySorting(_selectedOrderBy!, order)
          .then((_) {
            Navigator.pop(context);
          });
    } else {
      Navigator.pop(context);
    }
  }

  void _showSortBottomSheet(BuildContext buildContext) {
    final provider = context.read<GetAllDepartmentsProvider>();

    if (_selectedOrderBy == null) {
      _selectedOrderBy = provider.orderBy;
      _selectedOrder = provider.order;
    }

    showModalBottomSheet(
      context: buildContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(buildContext).size.width,
      ),
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isTablet = ScreenUtil().screenWidth > 600;
            return SafeArea(
              top: false,
              child: Stack(
                alignment: Alignment.topCenter,
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: isTablet ? -35.h : -50.h,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(modalContext),
                      child: Container(
                        width: isTablet ? 30.w : 45.w,
                        height: isTablet ? 30.h : 45.h,
                        decoration: const BoxDecoration(
                          color: Color(0xFF484640),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 12.sp : 16.sp,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 15.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(14.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/sort1.png',
                                  width: isTablet ? 12.w : 18.w,
                                  height: isTablet ? 12.h : 18.h,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  "Sort By",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 14.w : 20.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        _buildSortOption(
                          modalContext,
                          setModalState,
                          field: "Department Name",
                          value: "department",
                          isTablet: isTablet,
                        ),
                        _buildSortOption(
                          modalContext,
                          setModalState,
                          field: "Created Date",
                          value: "createdDate",
                          isTablet: isTablet,
                        ),
                        SizedBox(height: 12.h),
                        Divider(height: 1.h, color: Colors.grey.shade300),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ),
                                  Text(
                                    _selectedOrderBy != null
                                        ? (_selectedOrderBy == 'department'
                                                  ? 'Department Name'
                                                  : 'Created Date') +
                                              (_selectedOrder != null
                                                  ? (_selectedOrderBy ==
                                                            'department'
                                                        ? ' (${_selectedOrder == 'asc' ? 'A to Z' : 'Z to A'})'
                                                        : ' (${_selectedOrder == 'asc' ? 'Old to New' : 'New to Old'})')
                                                  : '')
                                        : "None",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: _applySorting,
                                  child: Container(
                                    width: isTablet ? 50.w : 70.w,
                                    height: isTablet ? 22.h : 30.h,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF75985E),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      "Apply",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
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
                ],
              ),
            );
          },
        );
      },
    ).then((_) {

      final provider = context.read<GetAllDepartmentsProvider>();
      _selectedOrderBy = provider.orderBy;
      _selectedOrder = provider.order;
    });
  }

  Widget _buildSortOption(
    BuildContext context,
    StateSetter setModalState, {
    required String field,
    required String value,
    required bool isTablet,
  }) {
    final isSelected = _selectedOrderBy == value;
    final isCreatedDate = value == "createdDate";

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected && !isCreatedDate) {
            _selectedOrder = _selectedOrder == 'asc' ? 'desc' : 'asc';
          } else if (isSelected && isCreatedDate) {
            _selectedOrder = _selectedOrder == 'asc' ? 'desc' : 'asc';
          } else {
            _selectedOrderBy = value;
            _selectedOrder = isCreatedDate ? 'desc' : 'asc';
          }
        });
      },
      child: Container(
        height: isTablet ? 26.h : 34.h,
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: isTablet ? 0.8 : 1.3,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(field, style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp)),
            if (isSelected && !isCreatedDate)
              Row(
                children: [
                  Text(
                    _selectedOrder == 'desc' ? "Z to A" : "A to Z",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    _selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: isTablet ? 10.sp : 14.sp,
                    color: const Color(0xFF90929E),
                  ),
                ],
              ),
            if (isSelected && isCreatedDate)
              Row(
                children: [
                  Text(
                    _selectedOrder == 'desc' ? "New to Old" : "Old to New",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    _selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: isTablet ? 10.sp : 14.sp,
                    color: const Color(0xFF90929E),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GetAllDepartmentsProvider>(
      builder: (context, provider, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateDepartmentOptions();
        });

        final departments = provider.departments;
        final groupedDepartments = provider.getDepartmentsGroupedByDate();
        final bool isEmpty = departments.isEmpty;
        final bool isLoading = provider.isLoading;

        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            bool isTablet = ScreenUtil().screenWidth > 600;
            return PopScope(
              canPop: false,
              onPopInvoked: (didPop) async {
                if (!didPop) {
                  await NavigationHelper.navigateToMasterControl(context);
                }
              },
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(80.h),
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
                          onTap: ()=>NavigationHelper.navigateToMasterControl(context),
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
                            child: _showSearch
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
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: TextField(
                                      controller: _searchController,
                                      focusNode: _searchFocusNode,
                                      autofocus: true,
                                      cursorColor: Colors.white,
                                      textAlign: TextAlign.start,
                                      onSubmitted: (_) => _performSearch(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      onChanged: (value) {
                                        provider.fetchDepartments(
                                          search: value,
                                        );
                                      },

                                      decoration: InputDecoration(
                                        hintText: "Search Department",
                                        hintStyle: TextStyle(
                                          color: Colors.white70,
                                          fontSize: isTablet ? 7.sp : 11.sp,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 8.h,
                                        ),
                                      ),
                                    ),
                                  )
                                : Text(
                                    "Department Management",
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
                              _showSearch = !_showSearch;
                              if (_showSearch) {
                                _searchFocusNode.requestFocus();
                              } else {
                                _clearSearch();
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

                body: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: [
                          Container(
                            color: Colors.white,
                            padding: EdgeInsets.fromLTRB(
                              15.w,
                              12.h,
                              15.w,
                              10.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "Organize your workforce by managing departmental divisions",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          color: const Color(0xFF303030),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () =>
                                          _showSortBottomSheet(context),
                                      child: Container(
                                        height: isTablet ? 22.h : 30.h,
                                        width: isTablet ? 22.w : 30.w,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            5.r,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFEDEDED),
                                          ),
                                        ),
                                        padding: EdgeInsets.all(
                                          isTablet ? 4.w : 6.w,
                                        ),
                                        alignment: Alignment.center,
                                        child: Image.asset(
                                          'assets/images/sort1.png',
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10.h),
                                Row(
                                  children: [
                                    FilterDropdowns(
                                      hint: "By Department",
                                      selectedValue: _selectedDepartment,
                                      onChanged: _applyDepartmentFilter,
                                      width: 130.w,
                                      items: _departmentOptions,
                                      isTablet: isTablet,
                                    ),
                                    SizedBox(width: 8.w),
                                    FilterDropdowns(
                                      hint: "By Status",
                                      selectedValue: _selectedStatus,
                                      onChanged: _applyStatusFilter,
                                      width: 100.w,
                                      items: const [
                                        'All',
                                        'Active',
                                        'Inactive',
                                      ],
                                      isTablet: isTablet,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          if (provider.errorMessage != null)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 15.w,
                                vertical: 8.h,
                              ),
                              color: Colors.red[50],
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      provider.errorMessage!,
                                      style: TextStyle(
                                        color: Colors.red[700],
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => provider.clearError(),
                                    child: Icon(
                                      Icons.close,
                                      size: 16.w,
                                      color: Colors.red[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                    Expanded(
                      child: isEmpty
                          ? SingleChildScrollView(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: isTablet ? 80.h : 100.h),
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/empty_department.png',
                                  width: isTablet ? 150.w : 250.w,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  "No departments found",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    color: const Color(0xFF666666),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  provider.searchQuery.isNotEmpty
                                      ? "Try a different search term"
                                      : "Add your first department",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    color: const Color(0xFF999999),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                          : RefreshIndicator(
                        onRefresh: () async {
                          await provider.refreshDepartments(
                            context: context,
                          );
                          _updateDepartmentOptions();
                        },
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                            vertical: 10.h,
                          ),
                          itemCount:
                          groupedDepartments.entries.length,
                          itemBuilder: (context, index) {
                            final entry = groupedDepartments.entries
                                .elementAt(index);
                            return Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: 6.h,
                                    top: 10.h,
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/calender.png',
                                        width: isTablet ? 12.w : 16.w,
                                        height: isTablet ? 12.h : 16.h,
                                      ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        entry.key,
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight:
                                          FontWeight.w600,
                                          color: const Color(
                                            0xFF444444,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ...entry.value.map(
                                      (dept) => DepartmentCard(
                                    department: dept,
                                    isTablet: isTablet,
                                        canEditAndDelete: _canCreate,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
                floatingActionButton: _canCreate
                    ? GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddDepartmentScreen(),
                      ),
                    ).then((_) {
                      provider.refreshDepartments(context: context);
                      _updateDepartmentOptions();
                    });
                  },
                  child: Container(
                    width: isTablet ? 100.w : 130.w,
                    height: isTablet ? 28.h : 35.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF75985E),
                      borderRadius: BorderRadius.circular(5.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x5975985E),
                          blurRadius: 30.0,
                          offset: const Offset(0.0, 4.0),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/add_round.png',
                          width: isTablet ? 12.w : 15.w,
                          height: isTablet ? 12.h : 15.h,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          "Add Department",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}


class DepartmentCard extends StatelessWidget {
  final Department department;
  final bool isTablet;
  final bool canEditAndDelete;

  const DepartmentCard({super.key, required this.department, required this.isTablet,required this.canEditAndDelete,});

  Color get _statusBackground =>
      department.status ? const Color(0xFFE9F9E5) : const Color(0xFFFFE5E5);

  Color get _statusBorder =>
      department.status ? const Color(0xFFB7E5AF) : const Color(0xFFF2CDCD);

  Color get _statusText =>
      department.status ? const Color(0xFF2E7D32) : const Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DepartmentDetailScreen(department: department,canEditAndDelete: canEditAndDelete,),
            ),
          ).then((_) {
            // Refresh data when returning from detail screen
            context.read<GetAllDepartmentsProvider>().refreshDepartments(
              context: context,
            );
          }),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        department.department,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF121319),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      // if (department.departmentCode != null)
                      //   Container(
                      //     padding: EdgeInsets.symmetric(
                      //       horizontal: 8.w,
                      //       vertical: 3.h,
                      //     ),
                      //     decoration: BoxDecoration(
                      //       color: const Color(0xFFB6BBD0),
                      //       borderRadius: BorderRadius.circular(5.r),
                      //     ),
                      //     child: Text(
                      //       department.departmentCode!,
                      //       style: TextStyle(
                      //         fontSize: isTablet ? 7.sp : 10.sp,
                      //         fontWeight: FontWeight.w500,
                      //         color: const Color(0xFFFFFFFF),
                      //       ),
                      //     ),
                      //   ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 6.w : 10.w,
                    vertical: isTablet ? 3.h : 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBackground,
                    border: Border.all(color: _statusBorder),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Text(
                    department.statusText,
                    style: TextStyle(
                      fontSize: isTablet ? 6.sp : 8.sp,
                      fontWeight: FontWeight.w600,
                      color: _statusText,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              department.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                color: const Color(0xFF5A5A5A),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
