import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/salary_staff/payrolll_attentance.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/permission_helper.dart';
import '../../providers/attendance/attendance_provider.dart';
import '../../providers/payroll/payroll_provider.dart';

class Employee {
  final int employeeId;
  final String name;
  final String? department;
  final List<String> buttons;
  final String currentStatus;
  final int? lookUpId;

  Employee({
    required this.employeeId,
    required this.name,
    required this.department,
    required this.buttons,
    required this.currentStatus,
    this.lookUpId,
  });
}

class DateItem {
  final String dayName;
  final int dayNumber;
  final DateTime date;

  DateItem({
    required this.dayName,
    required this.dayNumber,
    required this.date,
  });
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int _currentIndex = 0;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AttendanceProvider>(context, listen: false);
      provider.fetchAttendanceByDate(DateTime.now());
      provider.fetchAttendanceLookups();
    });
    _loadPermissions();
  }

  // final List<Widget> _screens = [
  //   const SizedBox.shrink(),
  //   StaffAttendancePayrollScreen(canEditAndDelete: _canCreate),
  // ];

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite(
        "staffattendanceandpayroll",
      );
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
    final payrollProvider = Provider.of<PayrollProvider>(
      context,
      listen: false,
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(title: "Staff Attendance and payroll"),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildAttendanceBody(),
          StaffAttendancePayrollScreen(canEditAndDelete: _canCreate),
        ],
      ),

      bottomNavigationBar: _buildBottomNav(payrollProvider),
    );
  }

  Widget _buildAttendanceBody() {
    return Consumer<AttendanceProvider>(
      builder: (context, provider, child) {
        // Show save success message
        // if (provider.saveMessage != null) {
        //   WidgetsBinding.instance.addPostFrameCallback((_) {
        //     ScaffoldMessenger.of(context).showSnackBar(
        //       SnackBar(
        //         content: Text(provider.saveMessage!),
        //         backgroundColor: Colors.green,
        //       ),
        //     );
        //     provider.clearSaveMessage();
        //   });
        // }

        if (provider.isLoading && provider.employees.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${provider.errorMessage}'),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    provider.fetchAttendanceByDate(provider.selectedDate);
                    provider.fetchAttendanceLookups();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final isTablet = ScreenUtil().screenWidth > 600;

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDateSelector(provider),
                SizedBox(height: isTablet ? 15.h : 10.h),
                _buildStatsGrid(provider),
                SizedBox(height: 10.h),
                _buildEmployeeList(provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateSelector(AttendanceProvider provider) {
    List<DateItem> weekDays = _getWeekDays(provider.selectedDate);
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      decoration: const BoxDecoration(color: Colors.white),
      padding: EdgeInsets.only(
        bottom: isTablet ? 8.h : 5.h,
        top: isTablet ? 8.h : 5.h,
        left: isTablet ? 12.w : 10.w,
        right: isTablet ? 12.w : 10.w,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 25.h,
                width: 35.w,
                padding: EdgeInsets.zero,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    Icons.arrow_back,
                    weight: 30,
                    color: Colors.grey[600],
                    size: isTablet ? 8.sp : 13.sp,
                  ),
                  onPressed: () {
                    final newDate = provider.selectedDate.subtract(
                      const Duration(days: 1),
                    );
                    provider.updateSelectedDate(newDate);
                  },
                ),
              ),
              GestureDetector(
                onTap: () {
                  _selectDate(context, provider);
                },
                child: Row(
                  children: [
                    Text(
                      DateFormat(
                        'EEEE, MMM d yyyy',
                      ).format(provider.selectedDate),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_outlined,
                      color: Color(0xFF1FA155),
                    ),
                  ],
                ),
              ),
              Container(
                height: 25.h,
                width: 35.w,
                padding: EdgeInsets.zero,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    Icons.arrow_forward,
                    color: Colors.grey[600],
                    size: isTablet ? 8.sp : 13.sp,
                  ),
                  onPressed: () {
                    final newDate = provider.selectedDate.add(
                      const Duration(days: 1),
                    );
                    provider.updateSelectedDate(newDate);
                  },
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFF4F5F4)),
          SizedBox(height: isTablet ? 10.h : 10.h),
          SizedBox(
            height: isTablet ? 60.h : 50.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: weekDays.length,
              itemBuilder: (context, index) {
                final item = weekDays[index];
                final isSelected =
                    item.date.day == provider.selectedDate.day &&
                    item.date.month == provider.selectedDate.month;

                return GestureDetector(
                  onTap: () {
                    provider.updateSelectedDate(item.date);
                  },
                  child: Container(
                    width: isTablet
                        ? MediaQuery.of(context).size.width / 7.2
                        : MediaQuery.of(context).size.width / 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        isTablet ? 6.r : 10.r,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.dayName,
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          CircleAvatar(
                            radius: 16.r,
                            backgroundColor: isSelected
                                ? const Color(0xFF00695C)
                                : Colors.transparent,
                            child: Text(
                              item.dayNumber.toString(),
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<DateItem> _getWeekDays(DateTime selectedDate) {
    List<DateItem> days = [];
    DateTime startOfWeek = selectedDate.subtract(
      Duration(days: selectedDate.weekday % 7),
    );
    for (int i = 0; i < 7; i++) {
      DateTime date = startOfWeek.add(Duration(days: i));
      days.add(
        DateItem(
          dayName: DateFormat('E').format(date).substring(0, 3),
          dayNumber: date.day,
          date: date,
        ),
      );
    }
    return days;
  }

  Future<void> _selectDate(
    BuildContext context,
    AttendanceProvider provider,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      useRootNavigator: false,
    );
    if (picked != null && picked != provider.selectedDate) {
      provider.updateSelectedDate(picked);
    }
  }

  Widget _buildStatsGrid(AttendanceProvider provider) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final data = provider.attendanceData;

    return GridView.count(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 12.w : 10.w,
        vertical: 0,
      ),
      crossAxisCount: isTablet ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: isTablet
          ? ((MediaQuery.of(context).size.width / 4) / 100)
          : (MediaQuery.of(context).size.width / 2) / 98,
      children: [
        _buildStatCard(
          'Present',
          '${data?.presentCount ?? 0}',
          'PR',
          const Color(0xFFE0F2F1),
          const Color(0xFF00695C),
          isTablet,
        ),
        _buildStatCard(
          'Absent',
          '${data?.absentCount ?? 0}',
          'AB',
          const Color(0xFFFFEBEE),
          const Color(0xFFC62828),
          isTablet,
        ),
        _buildStatCard(
          'Half Day',
          '${data?.halfDayCount ?? 0}',
          'HA',
          const Color(0xFFE3F2FD),
          const Color(0xFF1565C0),
          isTablet,
        ),
        _buildStatCard(
          'Paid Leaves',
          '${data?.paidLeaveCount ?? 0}',
          'PA',
          const Color(0xFFFFF8E1),
          const Color(0xFFEF6C00),
          isTablet,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
    String code,
    Color bgColor,
    Color codeColor,
    bool isTablet,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isTablet ? 6.r : 12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: isTablet ? 7.sp : 12.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            CircleAvatar(
              radius: isTablet ? 10.r : 20.r,
              backgroundColor: bgColor,
              child: Text(
                code,
                style: TextStyle(
                  color: codeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: isTablet ? 6.sp : 14.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeList(AttendanceProvider provider) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final employees = provider.employees;

    if (employees.isEmpty) {
      return Container(
        color: Colors.white,
        padding: EdgeInsets.all(20.h),
        child: Center(
          child: Text(
            'No employees found',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Colors.grey[600],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(color: Colors.white),
          padding: EdgeInsets.only(
            left: isTablet ? 12.w : 8.w,
            top: isTablet ? 12.h : 10.h,
            bottom: isTablet ? 12.h : 10.h,
          ),
          child: Text(
            'Employee List',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          color: Colors.white,
          child: ListView.builder(
            itemCount: employees.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final employee = employees[index];
              return Column(
                children: [
                  _buildEmployeeListItem(employee, isTablet),
                  SizedBox(height: isTablet ? 10.h : 5.h),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeListItem(Employee employee, bool isTablet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: isTablet ? 12.w : 8.w),
      padding: EdgeInsets.symmetric(
        vertical: isTablet ? 12.h : 12.h,
        horizontal: isTablet ? 10.w : 8.w,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFF4F4F4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  employee.department!,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (_canCreate) ..._buildQuickActionButtons(employee, isTablet),

          Container(
            height: isTablet ? 20.h : 25.h,
            width: isTablet ? 20.h : 28.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FF),
              borderRadius: BorderRadius.circular(isTablet ? 4.r : 8.r),
            ),
            alignment: Alignment.center,
            child: GestureDetector(
              onTap: () {
                if (!_canCreate) return;
                _showAttendanceBottomSheet(context, employee);
              },
              child: Icon(
                Icons.more_vert,
                color: const Color(0xFF2263ED),
                size: isTablet ? 8.sp : 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildQuickActionButtons(Employee employee, bool isTablet) {
    return [
      _buildAttendanceButton('P', isTablet, employee, 0),
      SizedBox(width: 5.w),
      _buildAttendanceButton('A', isTablet, employee, 1),
      SizedBox(width: 5.w),
    ];
  }

  Widget _buildAttendanceButton(
    String label,
    bool isTablet,
    Employee employee,
    int buttonIndex,
  ) {
    Color getButtonColor() {
      if (employee.lookUpId == null) {
        return Colors.white;
      }

      switch (employee.lookUpId) {
        case 1: // Present
          return label == 'P' ? Colors.green.withOpacity(0.8) : Colors.white;
        case 2: // Absent
          return label == 'A' ? Colors.red.withOpacity(0.8) : Colors.white;
        case 3: // Paid Leave
          return label == 'A' ? Colors.orange : Colors.white;
        case 4: // Half Day
          return label == 'A' ? Colors.blue : Colors.white;
        case 5: // Holiday
          return label == 'A' ? Colors.purple : Colors.white;
        default:
          return Colors.white;
      }
    }

    // Determine text color based on background
    Color getTextColor() {
      final bgColor = getButtonColor();
      return bgColor == Colors.white ? Colors.grey[700]! : Colors.white;
    }

    String getButtonText() {
      if (employee.lookUpId == null) return label;

      switch (employee.lookUpId) {
        case 1: // Present
          return label == 'P' ? 'P' : 'A';
        case 2: // Absent
          return label == 'A' ? 'A' : 'P';
        case 3: // Paid Leave
          // First button (P) stays 'P', second button (A) shows 'L'
          return label == 'A' ? 'L' : 'P';
        case 4: // Half Day
          // First button (P) stays 'P', second button (A) shows 'H'
          return label == 'A' ? 'H' : 'P';
        case 5: // Holiday
          // First button (P) stays 'P', second button (A) shows 'HD'
          return label == 'A' ? 'HD' : 'P';
        default:
          return label;
      }
    }

    return Consumer<AttendanceProvider>(
      builder: (context, provider, child) {
        return InkWell(
          onTap: () {
            if (provider.isSaving) return; // Prevent multiple clicks

            // For P and A buttons, directly call API without bottom sheet
            if (label == 'P' || label == 'A') {
              _saveAttendanceDirectly(context, employee, label, provider);
            }
          },
          child: Container(
            width: isTablet ? 25.w : 36.w,
            height: isTablet ? 25.h : 25.h,
            decoration: BoxDecoration(
              color: getButtonColor(),
              border: Border.all(
                color: getButtonColor() == Colors.white
                    ? Colors.grey[300]!
                    : getButtonColor(),
              ),
              borderRadius: BorderRadius.circular(isTablet ? 4.r : 8.r),
            ),
            child: Center(
              child:
                  provider.isSaving &&
                      provider.getSavingEmployeeId() == employee.employeeId
                  ? SizedBox(
                      width: 16.w,
                      height: 16.h,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          getTextColor(),
                        ),
                      ),
                    )
                  : Text(
                      getButtonText(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: getTextColor(),
                        fontSize: isTablet ? 7.sp : 12.sp,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  // New method for direct API call without bottom sheet
  void _saveAttendanceDirectly(
    BuildContext context,
    Employee employee,
    String status,
    AttendanceProvider provider,
  ) async {
    // Map button label to lookup name
    String lookupName = status == 'P' ? 'Present' : 'Absent';

    // Get the lookup ID for the selected status
    final lookup = provider.getLookupByName(lookupName);
    if (lookup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid attendance status: $lookupName'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get attendance ID if it exists
    final attendanceId = provider.getAttendanceIdForEmployee(
      employee.employeeId,
      provider.selectedDate,
    );

    // Call the API to save attendance
    final success = await provider.saveAttendance(
      employeeId: employee.employeeId,
      employeeName: employee.name,
      lookUpId: lookup.id,
      date: provider.selectedDate,
      attendanceId: attendanceId,
    );

    if (!success && provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }
    // Success is handled by the provider's state update
  }

  // Method to show the attendance bottom sheet with dynamic data
  void _showAttendanceBottomSheet(
    BuildContext context,
    Employee employee, {
    String? initialStatus,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;

    // Determine initial selection based on button click or current status
    String? selectedOption = initialStatus != null
        ? _getStatusNameFromShortCode(initialStatus, context)
        : employee.currentStatus;

    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (BuildContext context) {
        return Consumer<AttendanceProvider>(
          builder: (context, provider, child) {
            return StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
                return Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // --- Floating Close Button ---
                    Positioned(
                      top: isTablet ? -65.h : -55.h,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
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

                    // --- Main Bottom Sheet ---
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16.w : 16.w,
                        vertical: isTablet ? 20.h : 20.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(isTablet ? 10.r : 14.r),
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              employee.name,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Consumer<AttendanceProvider>(
                              builder: (context, provider, child) {
                                return Text(
                                  DateFormat(
                                    'MMM d, yyyy',
                                  ).format(provider.selectedDate),
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    color: Colors.grey[600],
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: isTablet ? 18.h : 15.h),

                            // Dynamic lookup buttons
                            if (provider.attendanceLookups.isNotEmpty)
                              Wrap(
                                spacing: 5.w,
                                runSpacing: 5.h,
                                children: provider.attendanceLookups.map((
                                  lookup,
                                ) {
                                  return _buildAttendanceChoiceButton(
                                    lookup.name,
                                    selectedOption,
                                    () => setModalState(
                                      () => selectedOption = lookup.name,
                                    ),
                                    isTablet,
                                  );
                                }).toList(),
                              )
                            else
                              const Center(child: CircularProgressIndicator()),

                            SizedBox(height: isTablet ? 15.h : 25.h),
                            SizedBox(
                              height: isTablet ? 30.h : 38.h,
                              width: double.infinity,
                              child: Consumer<AttendanceProvider>(
                                builder: (context, provider, child) {
                                  return ElevatedButton(
                                    onPressed: provider.isSaving
                                        ? null
                                        : () {
                                            _saveAttendance(
                                              context,
                                              employee,
                                              selectedOption!,
                                              provider,
                                            );
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF75985E),
                                      padding: EdgeInsets.symmetric(
                                        vertical: isTablet ? 10.h : 12.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          isTablet ? 6.r : 8.r,
                                        ),
                                      ),
                                    ),
                                    child: provider.isSaving
                                        ? SizedBox(
                                            width: 20.w,
                                            height: 20.h,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                            ),
                                          )
                                        : Text(
                                            'Save',
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: Colors.white,
                                            ),
                                          ),
                                  );
                                },
                              ),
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
      },
    );
  }

  // Helper method to get status name from short code
  String _getStatusNameFromShortCode(String shortCode, BuildContext context) {
    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    final lookup = provider.getLookupByShortCode(shortCode);
    return lookup?.name ?? 'Present'; // Default to Present if not found
  }

  // Method to save attendance
  void _saveAttendance(
    BuildContext context,
    Employee employee,
    String selectedStatus,
    AttendanceProvider provider,
  ) async {
    // Get the lookup ID for the selected status
    final lookup = provider.getLookupByName(selectedStatus);
    if (lookup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid attendance status: $selectedStatus'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get attendance ID if it exists
    final attendanceId = provider.getAttendanceIdForEmployee(
      employee.employeeId,
      provider.selectedDate,
    );

    // Call the API to save attendance
    final success = await provider.saveAttendance(
      employeeId: employee.employeeId,
      employeeName: employee.name,
      lookUpId: lookup.id,
      date: provider.selectedDate,
      attendanceId: attendanceId,
    );

    if (success) {
      // Success message is handled in the provider
      Navigator.pop(context);
    } else {
      // Error message is handled in the provider
      if (provider.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildAttendanceChoiceButton(
    String title,
    String? selectedOption,
    VoidCallback onPressed,
    bool isTablet,
  ) {
    final bool isSelected = title == selectedOption;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 13.w : 16.w,
          vertical: isTablet ? 8.h : 10.h,
        ),
        backgroundColor: isSelected
            ? const Color(0xFF52723E)
            : Colors.transparent,
        side: BorderSide(
          color: isSelected ? const Color(0xFF52723E) : Colors.grey.shade400,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: isTablet ? 6.sp : 10.sp,
        ),
      ),
    );
  }

  Widget _buildBottomNav(PayrollProvider payrollprovider) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) {
            payrollprovider.fetchPayrollSummary();
          }
        },
        selectedItemColor: const Color(0xFF00695C),
        unselectedItemColor: Colors.grey[600],
        showUnselectedLabels: true,
        selectedFontSize: isTablet ? 8.sp : 12.sp,
        unselectedFontSize: isTablet ? 7.sp : 10.sp,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/attendance_out.png',
              width: isTablet ? 15.w : 20.w,
              height: isTablet ? 15.h : 20.h,
            ),
            activeIcon: Image.asset(
              'assets/images/attendance_in.png',
              width: isTablet ? 15.w : 20.w,
              height: isTablet ? 15.h : 20.h,
            ),
            label: 'Attendance',
          ),

          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/cash_grey.png',
              width: isTablet ? 15.w : 20.w,
              height: isTablet ? 15.h : 20.h,
            ),
            activeIcon: Image.asset(
              'assets/images/cash.png',
              width: isTablet ? 15.w : 20.w,
              height: isTablet ? 15.h : 20.h,
            ),
            label: 'Payroll',
          ),
        ],
      ),
    );
  }
}
