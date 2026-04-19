import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/calendar_widget.dart';
import 'package:hms_backoffice/widgets/filterdropdown/filter_dropdown.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/employee/getall_employee_details_model.dart';
import '../../providers/employee/getall_employees_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../menu/menu_screen.dart';
import 'create_employee_screen.dart';
import 'employe_details_screen.dart';

class EmployeeManagementScreen extends StatefulWidget {
  const EmployeeManagementScreen({super.key});

  @override
  State<EmployeeManagementScreen> createState() =>
      _EmployeeManagementScreenState();
}

class _EmployeeManagementScreenState extends State<EmployeeManagementScreen> {
  String _selectedRole = 'All';
  String _selectedStatus = 'All';
  String _selectedDepartment = 'All';
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<GetAllEmployeesProvider>(context, listen: false,).fetchAllEmployees(context: context,);
      Provider.of<GetAllEmployeesProvider>(context, listen: false,).clearData();
      Provider.of<GetAllEmployeesProvider>(context, listen: false,).applySorting('createdDate', 'desc');

    });
    _loadPermissions();
  }

  void _onMoreSelected(EmployeeModel employee, String value) {
    if (value == 'edit') {
      pushFast(context, CreateEmployeeScreen(employee: employee,canEditAndDelete: _canCreate,), ms: 100);
    }
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("employees");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  List<EmployeeModel> _filterAndSearch(
      List<EmployeeModel> employees,
      String role,
      String status,
      String searchTerm,
      ) {
    final lowerCaseSearchTerm = searchTerm.toLowerCase();
    return employees.where((e) {
      if (status == 'Active' && !e.isActive) return false;
      if (status == 'Inactive' && e.isActive) return false;

      if (role != 'All' && (e.designation ?? '') != role) return false;

      if (searchTerm.isNotEmpty) {
        final displayName = ('${e.firstName ?? ''} ${e.lastName ?? ''}')
            .trim()
            .toLowerCase();
        if (!displayName.contains(lowerCaseSearchTerm)) return false;
      }
      return true;
    }).toList();
  }

  String _formatDateForGrouping(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return 'No Date';
    }

    try {
      final dateTime = DateTime.parse(dateString);
      return _formatDate(dateTime);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String _formatDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          // Navigator.of(context).pop();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MenuScreen()),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
          return Scaffold(
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(120.h),
              child: Container(
                decoration: const BoxDecoration(color: Color(0xFF75985E)),
                padding: EdgeInsets.only(
                  top: 45.h,
                  left: 12.w,
                  right: 12.w,
                  bottom: 5.h,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () =>   Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => MenuScreen()),
                      ),
                      child: SizedBox(
                        height: isTablet ? 20.h : 30.h,
                        width: isTablet ? 20.w : 29.w,
                        child: Image.asset('assets/images/green_back.png'),
                      ),
                    ),
                    SizedBox(width: 10.h),
                    Expanded(
                      child: _showSearch == true
                          ? SizedBox(
                        height: 30.h,
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {});
                          },
                          cursorColor: Colors.white,
                          decoration: InputDecoration(
                            hintText: 'Search by employee name...',
                            hintStyle: TextStyle(color: Colors.white),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.r),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.2),
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 10.h,
                              horizontal: 10.w,
                            ),
                          ),
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 7.sp : 12.sp),
                        ),
                      )
                          : Text(
                        "Employee Management",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.h),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showSearch = !_showSearch;
                          if (!_showSearch) {
                            _searchController.clear();
                          }
                        });
                      },
                      child: Container(
                        height: isTablet ? 20.h : 30.h,
                        width: isTablet ? 20.w : 29.w,
                        child: Image.asset('assets/images/search_image.png'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            backgroundColor: const Color(0xFFF4F5F4),
            body: Stack(
              children: [
                Consumer<GetAllEmployeesProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.errorMessage != null) {
                      return Center(child: Text(provider.errorMessage!));
                    }

                    final employees = provider.employees;
                    if (employees.isEmpty) {
                      final roleItems = ['All'];
                      final deptItems = ['All'];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(isTablet, roleItems, deptItems),
                          _emptyStateWidget("Let's get your team set up!"),
                        ],
                      );
                    }

                    final designationSet = <String>{};
                    final departmentSet = <String>{};

                    for (final e in employees) {
                      final d = (e.designation ?? '').trim();
                      if (d.isNotEmpty) designationSet.add(d);
                      final dept = (e.departmentName ?? '').trim();
                      if (dept.isNotEmpty) departmentSet.add(dept);
                    }

                    final roleItems = ['All', ...designationSet.toList()..sort()];
                    final deptItems = ['All', ...departmentSet.toList()..sort()];

                    final displayRoleValue = roleItems.contains(_selectedRole)
                        ? _selectedRole
                        : 'All';
                    final displayDeptValue = deptItems.contains(_selectedDepartment)
                        ? _selectedDepartment
                        : 'All';

                    final filtered = _filterAndSearch(
                      employees,
                      displayRoleValue,
                      _selectedStatus,
                      _searchController.text,
                    );

                    final currentOrderBy = provider.orderBy;
                    // Group by createdDate for default view
                    final shouldGroupByDate =
                        currentOrderBy == null || currentOrderBy == 'employeeId';

                    if (shouldGroupByDate && filtered.isNotEmpty) {
                      return _buildDefaultGroupedView(
                        isTablet,
                        filtered,
                        provider,
                      );
                    } else {
                      return _buildFlatListView(isTablet, filtered, provider, groupByJoiningDate: shouldGroupByDate);
                    }
                  },
                ),
                if (_canCreate)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 22.h,
                  child: Center(
                    child: GestureDetector(
                      onTap: () =>
                          pushFast(context, CreateEmployeeScreen(canEditAndDelete: _canCreate,), ms: 100),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(5.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x5975985E),
                              blurRadius: 30,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add,
                              color: Colors.white,
                              size: isTablet ? 10.sp : 15.sp,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Add Employee",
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
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Uses employee.createdDate for default grouping
  Widget _buildDefaultGroupedView(
      bool isTablet,
      List<EmployeeModel> filtered,
      GetAllEmployeesProvider provider,
      ) {
    final Map<String, List<EmployeeModel>> groupedEmployees = {};

    for (final employee in filtered) {
      final dateKey = _formatDateForGrouping(employee.createdDate);
      if (!groupedEmployees.containsKey(dateKey)) {
        groupedEmployees[dateKey] = [];
      }
      groupedEmployees[dateKey]!.add(employee);
    }

    final sortedDates = groupedEmployees.keys.toList();


    final designationSet = <String>{};
    final departmentSet = <String>{};

    for (final e in provider.employees) {
      final d = (e.designation ?? '').trim();
      if (d.isNotEmpty) designationSet.add(d);
      final dept = (e.departmentName ?? '').trim();
      if (dept.isNotEmpty) departmentSet.add(dept);
    }

    final roleItems = ['All', ...designationSet.toList()..sort()];
    final deptItems = ['All', ...departmentSet.toList()..sort()];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(isTablet, roleItems, deptItems),
        SizedBox(height: 2.h),
        if (filtered.isEmpty)
          const Expanded(
            child: Center(
              child: Text("No employees match the selected filters"),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              itemCount: sortedDates.length,
              itemBuilder: (context, dateIndex) {
                final date = sortedDates[dateIndex];
                final employeesForDate = groupedEmployees[date]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Header
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: calendarwidget(date),
                    ),
                    SizedBox(height: 5.h),
                    // List of Employees in that group
                    ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: employeesForDate.length,
                      separatorBuilder: (_, __) => SizedBox(
                        height: isTablet ? 6.h : 6.h,
                      ),
                      itemBuilder: (context, index) {
                        final emp = employeesForDate[index];
                        final displayName =
                        ('${emp.firstName ?? ''} ${emp.lastName ?? ''}')
                            .trim();
                        return EmployeeCard(
                          date: date,
                          isTablet: isTablet,
                          name: displayName.isEmpty
                              ? (emp.employeeCode ?? 'Unknown')
                              : displayName,
                          phone: emp.mobileNumber ?? '',
                          role: emp.designation ?? '',
                          photoUrl: emp.photoUrl ?? '',
                          isActive: emp.isActive,
                          joiningDate: emp.joiningDate,
                          showJoiningDateInCard: false, // Hidden in grouped view
                          onMoreSelected: (val) => _onMoreSelected(emp, val),
                          onTap: () => pushFast(
                            context,
                            EmployeeDetailScreen(employee: emp,canEditAndDelete: _canCreate,),
                            ms: 100,
                          ),
                        );
                      },
                    ),
                    SizedBox(
                      height: isTablet ? 12.h : 20.h,
                    ),
                  ],
                );
              },
            ),
          ),
        SizedBox(height: 12.h),
      ],
    );
  }
  Widget _buildFlatListView(
      bool isTablet,
      List<EmployeeModel> filtered,
      GetAllEmployeesProvider provider, {
        required bool groupByJoiningDate,
      }) {
    final designationSet = <String>{};
    final departmentSet = <String>{};
    for (final e in provider.employees) {
      if (e.designation?.isNotEmpty ?? false) designationSet.add(e.designation!.trim());
      if (e.departmentName?.isNotEmpty ?? false) departmentSet.add(e.departmentName!.trim());
    }
    final roleItems = ['All', ...designationSet.toList()..sort()];
    final deptItems = ['All', ...departmentSet.toList()..sort()];

    final Map<String, List<EmployeeModel>> groupedEmployees = {};
    for (var emp in filtered) {
      // Choose the date based on active sort
      final dateStr = groupByJoiningDate
          ? _formatDateForGrouping(emp.joiningDate)
          : _formatDateForGrouping(emp.createdDate);

      groupedEmployees.putIfAbsent(dateStr, () => []).add(emp);
    }


    final List<String> sortedDateKeys = [];
    final Set<String> seen = {};
    for (var emp in filtered) {
      final dateStr = groupByJoiningDate
          ? _formatDateForGrouping(emp.joiningDate)
          : _formatDateForGrouping(emp.createdDate);
      if (seen.add(dateStr)) sortedDateKeys.add(dateStr);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(isTablet, roleItems, deptItems),
        SizedBox(height: 2.h),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            itemCount: sortedDateKeys.length,
            itemBuilder: (context, dateIndex) {
              final dateKey = sortedDateKeys[dateIndex];
              final employeesForDate = groupedEmployees[dateKey]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  calendarwidget(dateKey),
                  SizedBox(height: 8.h),
                  ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: employeesForDate.length,
                    separatorBuilder: (_, __) => SizedBox(height: 6.h),
                    itemBuilder: (context, index) {
                      final emp = employeesForDate[index];
                      final displayName = ('${emp.firstName ?? ''} ${emp.lastName ?? ''}').trim();

                      return EmployeeCard(
                        date: dateKey,
                        isTablet: isTablet,
                        name: displayName.isEmpty ? (emp.employeeCode ?? 'Unknown') : displayName,
                        phone: emp.mobileNumber ?? '',
                        role: emp.designation ?? '',
                        photoUrl: emp.photoUrl ?? '',
                        isActive: emp.isActive,
                        joiningDate: emp.joiningDate,
                        showJoiningDateInCard: !groupByJoiningDate,
                        onMoreSelected: (val) => _onMoreSelected(emp, val),
                        onTap: () => pushFast(
                          context,
                          EmployeeDetailScreen(employee: emp, canEditAndDelete: _canCreate),
                          ms: 100,
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 5.h),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  DateTime _parseDateFromDisplay(String displayDate) {
    final parts = displayDate.split(' ');
    if (parts.length != 3) return DateTime(1900); // Return a default/old date on failure

    const monthMap = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };

    try {
      final day = int.parse(parts[0]);
      final month = monthMap[parts[1]];
      final year = int.parse(parts[2]);
      if (month == null) return DateTime(1900);
      return DateTime(year, month, day);
    } catch (e) {
      return DateTime(1900);
    }
  }

  Widget _buildHeader(
      bool isTablet,
      List<String> roleItems,
      List<String> deptItems,
      ) {
    return Container(
      padding: isTablet
          ? EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h)
          : EdgeInsets.all(18.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  "Manage and organize your workforce efficiently",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: const Color(0xFF080808),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: () {
                  _showSortBottomSheet(context);
                },
                child: Container(
                  height: isTablet ? 20.h : 28.h,
                  width: isTablet ? 20.w : 28.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    border: Border.all(color: const Color(0xFFF4F4F6)),
                  ),
                  padding: EdgeInsets.all(isTablet ? 3.h : 5.h),
                  child: Center(
                    child: Image.asset(
                      'assets/images/sorts.png',
                      height: isTablet ? 12.h : 20.h,
                      width: isTablet ? 12.h : 20.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              SizedBox(
                width: isTablet ? 90.w : 110.w,
                child: FilterDropdown(
                  hint: "By Designation",
                  items: roleItems,
                  currentValue:
                  roleItems.contains(_selectedRole) ? _selectedRole : 'All',
                  onChanged: (v) => setState(() => _selectedRole = v ?? 'All'),
                  isTablet: isTablet,
                  dropdownWidth: isTablet ? 100.w : 150.w,
                ),
              ),
              SizedBox(width: 4.w),
              SizedBox(
                width: isTablet ? 90.w : 110.w,
                child: FilterDropdown(
                  isTablet: isTablet,
                  hint: "By Status",
                  items: ["All", "Active", "Inactive"],
                  currentValue: ["All", "Active", "Inactive"]
                      .contains(_selectedStatus)
                      ? _selectedStatus
                      : 'All',
                  onChanged: (v) =>
                      setState(() => _selectedStatus = v ?? 'All'),
                  dropdownWidth: isTablet ? 100.w : 150.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EmployeeCard extends StatelessWidget {
  final bool isTablet;
  final String name;
  final String phone;
  final String role;
  final String photoUrl;
  final String date;
  final bool isActive;
  final String? joiningDate;
  final bool showJoiningDateInCard; // New flag to control date display inside card
  final ValueChanged<String> onMoreSelected;
  final VoidCallback? onTap;

  const EmployeeCard({
    super.key,
    required this.isTablet,
    required this.name,
    required this.phone,
    required this.role,
    required this.photoUrl,
    required this.isActive,
    this.joiningDate,
    required this.onMoreSelected,
    this.onTap,
    required this.date,
    this.showJoiningDateInCard = true, // Default to true for flat views not sorted by date
  });

  String _formatJoiningDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return '';
    }
    try {
      final dateTime = DateTime.parse(dateString);
      final day = dateTime.day.toString().padLeft(2, '0');
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final month = months[dateTime.month - 1];
      final year = dateTime.year;
      return 'Joining Date: $day $month $year';
    } catch (e) {
      return '';
    }
  }

  String getInitial(String name) {
    if (name.trim().isEmpty) return "NA";
    return name.trim()[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final formattedJoiningDate = showJoiningDateInCard ? _formatJoiningDate(joiningDate) : '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isTablet ? 8.h : 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: const Color(0xFFF4F4F6)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0A000000),
              spreadRadius: 0,
              blurRadius: 25,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: isTablet ? 15.r : 20.r,
              backgroundColor: const Color(0xFF00737F).withOpacity(0.6),
              child: ClipOval(
                child: photoUrl.isNotEmpty
                    ? Image.network(
                  '${BaseUrl.imageUrl}$photoUrl',
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        getInitial(name,),
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  },
                )
                    : Text(
                  getInitial(name,),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    role.isNotEmpty?role:'Not Specified',
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: const Color(0xFF4260BA),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    phone,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: const Color(0xFF666666),
                    ),
                  ),
                  if (formattedJoiningDate.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Text(
                        formattedJoiningDate,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          color: const Color(0xFF666666),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFECFDF3)
                    : const Color(0xFFFEF3F2),
                borderRadius: BorderRadius.circular(5.r),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFFABEFC6)
                      : const Color(0xFFFECDCA),
                ),
              ),
              child: Text(
                isActive ? 'Active' : 'Inactive',
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF067647)
                      : const Color(0xFFB42318),
                ),
              ),
            ),
            SizedBox(width: 8.w),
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
          'assets/images/employee.png',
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
          'It looks like there are no employees here yet.Add your first team member to get started.',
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

void _showSortBottomSheet(BuildContext buildContext) {
  final provider = Provider.of<GetAllEmployeesProvider>(
    buildContext,
    listen: false,
  );

  showModalBottomSheet(
    context: buildContext,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: MediaQuery.of(buildContext).size.width,
    ),
    builder: (modalContext) {
      final bool isTablet =
          MediaQuery.of(modalContext).size.shortestSide >= 600;

      String? selectedOrderBy = provider.orderBy;
      String? selectedOrder = provider.order;

      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(modalContext),
                  child: Container(
                    width: isTablet ? 35.w : 45.w,
                    height: isTablet ? 35.h : 45.h,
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 15.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(13.r),
                    ),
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
                                'assets/images/filtericon.png',
                                width: isTablet ? 14.w : 18.w,
                                height: isTablet ? 14.h : 18.h,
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
                            onTap: () => Navigator.pop(modalContext),
                            child: Icon(
                              Icons.close,
                              size: isTablet ? 14.w : 20.w,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isTablet ? 18.h : 26.h),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selectedOrderBy == 'firstName') {
                              selectedOrder =
                              selectedOrder == 'asc' ? 'desc' : 'asc';
                            } else {
                              selectedOrderBy = 'firstName';
                              selectedOrder = 'asc';
                            }
                          });
                        },
                        child: Container(
                          width: 370.w,
                          height: isTablet ? 30.h : 35.h,
                          padding: EdgeInsets.only(left: 10.w, right: 8.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: selectedOrderBy == 'firstName'
                                  ? const Color(0xFF75985E)
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Employee Name",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: const Color(0xFF121319),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    selectedOrderBy == 'firstName'
                                        ? (selectedOrder == 'desc'
                                        ? "Z to A"
                                        : "A to Z")
                                        : "",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF90929E),
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  if (selectedOrderBy == 'firstName')
                                    Icon(
                                      selectedOrder == 'desc'
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: isTablet ? 12.sp : 14.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 8.h : 12.h),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selectedOrderBy == 'designation') {
                              selectedOrder =
                              selectedOrder == 'asc' ? 'desc' : 'asc';
                            } else {
                              selectedOrderBy = 'designation';
                              selectedOrder = 'asc';
                            }
                          });
                        },
                        child: Container(
                          width: 370.w,
                          height: isTablet ? 30.h : 35.h,
                          padding: EdgeInsets.only(left: 10.w, right: 8.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: selectedOrderBy == 'designation'
                                  ? const Color(0xFF75985E)
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Designation",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: const Color(0xFF121319),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    selectedOrderBy == 'designation'
                                        ? (selectedOrder == 'desc'
                                        ? "Z to A"
                                        : "A to Z")
                                        : "",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF90929E),
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  if (selectedOrderBy == 'designation')
                                    Icon(
                                      selectedOrder == 'desc'
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: isTablet ? 12.sp : 14.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 8.h : 12.h),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selectedOrderBy == 'joiningDate') {
                              selectedOrder =
                              selectedOrder == 'asc' ? 'desc' : 'asc';
                            } else {
                              selectedOrderBy = 'joiningDate';
                              selectedOrder = 'asc';
                            }
                          });
                        },
                        child: Container(
                          width: 370.w,
                          height: isTablet ? 30.h : 35.h,
                          padding: EdgeInsets.only(left: 10.w, right: 8.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: selectedOrderBy == 'joiningDate'
                                  ? const Color(0xFF75985E)
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Joining Date",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: const Color(0xFF121319),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    selectedOrderBy == 'joiningDate'
                                        ? (selectedOrder == 'desc'
                                        ? "New to Old"
                                        : "Old to New")
                                        : "",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF90929E),
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  if (selectedOrderBy == 'joiningDate')
                                    Icon(
                                      selectedOrder == 'desc'
                                          ? Icons.arrow_downward_rounded
                                          : Icons.arrow_upward_rounded,
                                      size: isTablet ? 12.sp : 14.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 8.h : 12.h),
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
                                selectedOrderBy == 'firstName'
                                    ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                    : selectedOrderBy == 'designation'
                                    ? "Designation ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                    : selectedOrderBy == 'joiningDate'
                                    ? "Date ${selectedOrder == 'asc' ? 'Old-New' : 'New-Old'}"
                                    : "None",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              if (selectedOrderBy != null)
                                GestureDetector(
                                  onTap: () {
                                    provider.clearSort().then((_) {
                                      Navigator.pop(modalContext);
                                    });
                                  },
                                  child: Container(
                                    width: 70.w,
                                    height: isTablet ? 25.h : 30.h,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "Clear",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              SizedBox(width: 8.w),
                              GestureDetector(
                                onTap: () {
                                  if (selectedOrderBy != null &&
                                      selectedOrder != null) {
                                    print(
                                      'Applying sort: $selectedOrderBy, $selectedOrder',
                                    );
                                    provider
                                        .applySorting(
                                      selectedOrderBy!,
                                      selectedOrder!,
                                    )
                                        .then((_) {
                                      Navigator.pop(modalContext);
                                    });
                                  } else {
                                    provider.clearSort().then((_) {
                                      Navigator.pop(modalContext);
                                    });
                                  }
                                },
                                child: Container(
                                  width: 70.w,
                                  height: isTablet ? 25.h : 30.h,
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
                                        fontSize: isTablet ? 7.sp : 12.sp,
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
                    ],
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