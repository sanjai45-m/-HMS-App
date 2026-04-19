import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/payroll/employee_salary_model.dart';
import '../../providers/payroll/employee_salary_provider.dart';
import 'make_payment_screen.dart';

class EmployeeAttendancePayrollPage extends StatefulWidget {
  final String employeeName;
  final double totalPending;
  final double lastMonthDue;
  final int employeeId;

  const EmployeeAttendancePayrollPage({
    super.key,
    required this.employeeName,
    required this.totalPending,
    required this.lastMonthDue,
    required this.employeeId,
  });

  @override
  State<EmployeeAttendancePayrollPage> createState() =>
      _EmployeeAttendancePayrollPageState();
}

class _EmployeeAttendancePayrollPageState
    extends State<EmployeeAttendancePayrollPage>
    with SingleTickerProviderStateMixin {
  DateTime selectedDate = DateTime.now();
  int currentMonth = DateTime.now().month;
  int currentYear = DateTime.now().year;
  int daysInMonth = 0;
  int _selectedTab = 0;
  late TabController _tabController;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    daysInMonth = DateUtils.getDaysInMonth(currentYear, currentMonth);
    _tabController = TabController(length: 2, vsync: this);
    _pageController = PageController();

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _pageController.animateToPage(
          _tabController.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        setState(() {
          _selectedTab = _tabController.index;
        });
        _pageController.animateToPage(
          _tabController.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchEmployeeSalaryData();
    });
  }

  void _fetchEmployeeSalaryData() {
    final provider = Provider.of<EmployeeSalaryProvider>(
      context,
      listen: false,
    );
    provider.fetchEmployeeSalaryDetail(
      employeeId: widget.employeeId,
      month: currentMonth,
      year: currentYear,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: GradientAppBar(title: widget.employeeName),
      body: Consumer<EmployeeSalaryProvider>(
        builder: (context, provider, child) {
          final salaryData = provider.employeeSalaryData;

          return Column(
            children: [
              // Pending & Due Info
              Container(
                width: width,
                color: const Color(0xFFF4F5F4),
                padding: EdgeInsets.symmetric(
                  vertical: height * 0.02,
                  horizontal: width * 0.04,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoCard(
                      "Total Pending",
                      "₹ ${salaryData?.pendingTillMonth.toStringAsFixed(2)} ",
                      width,
                      showArrow: true,
                    ),
                    _buildInfoCard(
                      "Last Month (Due)",
                      "₹ ${salaryData?.payableForMonth.toStringAsFixed(2) ?? '0.00'}",
                      width,
                      showArrow: false,
                    ),
                  ],
                ),
              ),

              // Attendance & Payroll Tabs
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: height * 0.01,
                ),
                child: Container(
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      // Attendance Tab
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            _tabController.animateTo(0);
                          },
                          child: Container(
                            color: Colors.transparent,
                            child: AnimatedBuilder(
                              animation: _tabController.animation!,
                              builder: (context, child) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: Text(
                                          "Attendance",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: _selectedTab == 0
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                            color: _selectedTab == 0
                                                ? const Color(0xFF1FA155)
                                                : Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 2,
                                      color: Color.lerp(
                                        Colors.transparent,
                                        const Color(0xFF1FA155),
                                        1 - _tabController.animation!.value,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      // Payroll Tab
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            _tabController.animateTo(1);
                          },
                          child: Container(
                            color: Colors.transparent,
                            child: AnimatedBuilder(
                              animation: _tabController.animation!,
                              builder: (context, child) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(child: Center(child: child)),
                                    Container(
                                      height: 2,
                                      color: Color.lerp(
                                        Colors.transparent,
                                        const Color(0xFF1FA155),
                                        _tabController.animation!.value,
                                      ),
                                    ),
                                  ],
                                );
                              },
                              child: Text(
                                "Payroll",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: _selectedTab == 1
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: _selectedTab == 1
                                      ? const Color(0xFF1FA155)
                                      : Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    _tabController.animateTo(index);
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                  children: [
                    _buildAttendanceView(width, height, salaryData),
                    _buildPayrollView(salaryData),
                  ],
                ),
              ),
              // Make Payment Button
              _buildMakePaymentButton(height, width),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMonthHeader(double width) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                DateFormat(
                  'MMMM yyyy',
                ).format(DateTime(currentYear, currentMonth)),
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : width * 0.04,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: _prevMonth,
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              ),
              IconButton(
                onPressed: _nextMonth,
                icon: const Icon(Icons.arrow_forward_ios, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceSummaryCards(
      double width,
      double height,
      EmployeeSalaryDetailResponse? salaryData,
      ) {
    return Column(
      children: [
        // Attendance Summary Cards
        Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.04),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAttendanceSummary(
                "Present",
                "PR",
                Colors.green[100]!,
                salaryData?.presentDays ?? 0,
              ),
              _buildAttendanceSummary(
                "Absent",
                "AB",
                Colors.red[100]!,
                salaryData?.absentDays ?? 0,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: height * 0.008,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAttendanceSummary(
                "Half Day",
                "HA",
                Colors.blue[100]!,
                salaryData?.halfDays ?? 0,
              ),
              _buildAttendanceSummary(
                "Paid Leaves",
                "PA",
                Colors.amber[100]!,
                salaryData?.paidLeaveDays ?? 0,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceView(
      double width,
      double height,
      EmployeeSalaryDetailResponse? salaryData,
      ) {
    return Column(
      children: [
        _buildMonthHeader(width),
        _buildAttendanceSummaryCards(width, height, salaryData),
        SizedBox(height: height * 0.01),

        // Calendar
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.04),
            child: _buildCalendar(width, salaryData?.attendanceDays ?? []),
          ),
        ),
      ],
    );
  }

  Widget _buildPayrollView(EmployeeSalaryDetailResponse? salaryData) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final totalPayments =
        salaryData?.payments.fold(
          0.0,
              (sum, payment) => sum + payment.amount,
        ) ??
            0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    DateFormat(
                      'MMMM yyyy',
                    ).format(DateTime(currentYear, currentMonth)),
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Colors.green,
                  ),
                ],
              ),
              Row(
                children: [
                  _arrowButton(Icons.arrow_back_ios_new, _prevMonth),
                  SizedBox(width: 4.w),
                  _arrowButton(Icons.arrow_forward_ios, _nextMonth),
                ],
              ),
            ],
          ),
        ),

        // Earnings Section
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              _buildPayrollRow(
                "Monthly Salary",
                "₹ ${NumberFormat("#,##0.00", "en_IN").format(salaryData?.monthlySalary ?? 0.0)}",
              ),
              const SizedBox(height: 6),
              _buildPayrollRow(
                "Earnings",
                "₹ ${NumberFormat("#,##0.00", "en_IN").format(salaryData?.payableForMonth ?? 0.0)}",
              ),
              const SizedBox(height: 6),
              _buildPayrollRow(
                "Previous Month Balance",
                "₹ ${salaryData?.pendingTillMonth.toStringAsFixed(2)} ",
              ),
              const SizedBox(height: 6),
              _buildPayrollRow(
                "Total Payments",
                "₹ ${NumberFormat("#,##0.00", "en_IN").format(totalPayments)}",
              ),
            ],
          ),
        ),

        // Payment List Section
        if (salaryData?.payments.isNotEmpty ?? false) ...[
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              "Payment History",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: salaryData!.payments.length,
              itemBuilder: (context, index) {
                final payment = salaryData.payments[index];
                return _buildPaymentCard(payment, index);
              },
            ),
          ),
        ] else ...[
          SizedBox(height: 16.h),
          Expanded(
            child: Center(
              child: Text(
                "No payments found",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentCard(Payment payment, int index) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final date = DateTime.tryParse(payment.transactionDate);
    final formattedDate = date != null
        ? DateFormat('dd MMM yyyy - hh:mm a').format(date)
        : 'Invalid Date';

    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 6.h : 8.h),
      padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF3F3F3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Payment Icon
          Container(
            width: isTablet ? 28.w : 40.w,
            height: isTablet ? 28.w : 40.w,
            decoration: BoxDecoration(
              color: _getPaymentTypeColor(payment.paymentType),
              borderRadius: BorderRadius.circular(isTablet ? 6 : 8),
            ),
            child: Icon(
              _getPaymentTypeIcon(payment.paymentType),
              color: Colors.white,
              size: isTablet ? 14.w : 20.w,
            ),
          ),
          SizedBox(width: isTablet ? 8.w : 12.w),

          // Payment Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      payment.paymentType,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      "₹ ${NumberFormat("#,##0.00", "en_IN").format(payment.amount)}",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isTablet ? 2.h : 4.h),
                Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 11.sp,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: isTablet ? 2.h : 4.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 4.w : 6.w,
                        vertical: isTablet ? 1.h : 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        payment.paymentMode,
                        style: TextStyle(
                          fontSize: isTablet ? 6.sp : 10.sp,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (payment.remarks != null &&
                        payment.remarks!.isNotEmpty) ...[
                      SizedBox(width: isTablet ? 6.w : 8.w),
                      Expanded(
                        child: Text(
                          payment.remarks!,
                          style: TextStyle(
                            fontSize: isTablet ? 6.sp : 10.sp,
                            color: Colors.grey[600],
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 8.w : 12.w),
          // Edit Button - Updated to navigate to MakePaymentScreen
          GestureDetector(
            onTap: () {
              pushFast(
                context,
                MakePaymentScreen(
                  employeeId: widget.employeeId,
                  employeeName: widget.employeeName,
                  payment: payment, // Pass the payment data for editing
                ),
                ms: 100,
              );
            },
            child: Image.asset(
              "assets/images/edit_agent.png",
              height: isTablet ? 20.h : 30.h,
              width: isTablet ? 20.w : 30.w,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditPaymentDialog(Payment payment) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final amountController = TextEditingController(
      text: payment.amount.toString(),
    );
    final remarksController = TextEditingController(
      text: payment.remarks ?? '',
    );
    String? selectedPaymentMode = payment.paymentMode;
    String? selectedPaymentType = payment.paymentType;
    DateTime selectedDate =
        DateTime.tryParse(payment.transactionDate) ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Edit Payment",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Amount
              _buildEditDialogField(
                "Amount",
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Enter amount",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Payment Mode
              _buildEditDialogField(
                "Payment Mode",
                DropdownButtonFormField<String>(
                  value: selectedPaymentMode,
                  items: ["Cash", "Bank Transfer", "UPI"]
                      .map(
                        (mode) => DropdownMenuItem(
                      value: mode,
                      child: Text(
                        mode,
                        style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (value) => selectedPaymentMode = value,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Payment Type
              _buildEditDialogField(
                "Payment Type",
                DropdownButtonFormField<String>(
                  value: selectedPaymentType,
                  items: ["Salary", "Advance Payment", "Bonus"]
                      .map(
                        (type) => DropdownMenuItem(
                      value: type,
                      child: Text(
                        type,
                        style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (value) => selectedPaymentType = value,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Date
              _buildEditDialogField(
                "Transaction Date",
                GestureDetector(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      useRootNavigator: false,

                    );
                    if (picked != null && picked != selectedDate) {
                      selectedDate = picked;
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                        Icon(Icons.calendar_today, size: 16.w),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Remarks
              _buildEditDialogField(
                "Remarks",
                TextField(
                  controller: remarksController,
                  decoration: InputDecoration(
                    hintText: "Enter remarks",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Handle update payment logic here
              _updatePayment(
                payment,
                double.tryParse(amountController.text) ?? payment.amount,
                selectedPaymentMode ?? payment.paymentMode,
                selectedPaymentType ?? payment.paymentType,
                selectedDate,
                remarksController.text,
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF75985E),
            ),
            child: Text(
              "Update",
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditDialogField(String label, Widget field) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        field,
      ],
    );
  }

  void _showDeletePaymentDialog(Payment payment) {
    final isTablet = ScreenUtil().screenWidth > 600;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          "Delete Payment",
          style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
        ),
        content: Text(
          "Are you sure you want to delete this payment?",
          style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
            ),
          ),
          TextButton(
            onPressed: () {
              _deletePayment(payment);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(
              "Delete",
              style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _updatePayment(
      Payment payment,
      double amount,
      String paymentMode,
      String paymentType,
      DateTime transactionDate,
      String remarks,
      ) {
    // Implement update payment logic here
    print(
      'Updating payment: $amount, $paymentMode, $paymentType, $transactionDate, $remarks',
    );
    // Call your API to update the payment
  }

  void _deletePayment(Payment payment) {
    // Implement delete payment logic here
    print('Deleting payment: ${payment.amount}');
    // Call your API to delete the payment
  }

  Color _getPaymentTypeColor(String paymentType) {
    switch (paymentType.toLowerCase()) {
      case 'salary':
        return Colors.green;
      case 'advance payment':
        return Colors.orange;
      case 'bonus':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  IconData _getPaymentTypeIcon(String paymentType) {
    switch (paymentType.toLowerCase()) {
      case 'salary':
        return Icons.attach_money;
      case 'advance payment':
        return Icons.forward;
      case 'bonus':
        return Icons.card_giftcard;
      default:
        return Icons.payment;
    }
  }

  Widget _buildPayrollRow(String label, String amount) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF3F3F3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 30.h,
        width: 35.w,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE6E6E6)),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Icon(icon, size: 16, color: Colors.black87),
      ),
    );
  }

  Widget _buildMakePaymentButton(double height, double width) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.only(
        bottom: 20.h,
        left: width * 0.1,
        right: width * 0.1,
      ),
      child: SizedBox(
        height: 30.h,
        child: ElevatedButton(
          onPressed: () => pushFast(
            context,
            MakePaymentScreen(
              employeeId: widget.employeeId,
              employeeName: widget.employeeName,
            ),
            ms: 100,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF75985E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            "Make Payment",
            style: TextStyle(
              color: Colors.white,
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Widgets ----------------
  Widget _buildInfoCard(
      String title,
      String value,
      double width, {
        bool showArrow = false,
      }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: width * 0.44,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.08),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : width * 0.042,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 5.w),
              if (showArrow)
                Image.asset(
                  "assets/images/arrow_red_up.png",
                  height: 16.h,
                  width: 16.w,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceSummary(
      String label,
      String code,
      Color bgColor,
      int count,
      ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE6E6E6)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            Column(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: bgColor,
                  child: Text(
                    code,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar(double width, List<AttendanceDay> attendanceDays) {
    final isTablet = ScreenUtil().screenWidth > 600;
    // Create a map for quick lookup of attendance status by date
    final attendanceMap = <String, String>{};
    for (final day in attendanceDays) {
      attendanceMap[day.date] = day.status;
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
              .map(
                (d) => Expanded(
              child: Center(
                child: Text(
                  d,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : width * 0.032,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          )
              .toList(),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: isTablet ? 14 : 6,
              crossAxisSpacing: isTablet ? 14 : 6,
            ),
            itemBuilder: (context, index) {
              final day = index + 1;
              final dateStr = DateFormat(
                'yyyy-MM-dd',
              ).format(DateTime(currentYear, currentMonth, day));
              final status = attendanceMap[dateStr];
              final isToday =
                  day == DateTime.now().day &&
                      currentMonth == DateTime.now().month &&
                      currentYear == DateTime.now().year;

              // Determine background color based on status
              Color? backgroundColor;
              switch (status?.toLowerCase()) {
                case 'present':
                  backgroundColor = Colors.green.withOpacity(0.2);
                  break;
                case 'absent':
                  backgroundColor = Colors.red.withOpacity(0.2);
                  break;
                case 'paid leave':
                  backgroundColor = Colors.orange.withOpacity(0.2);
                  break;
                case 'half day':
                  backgroundColor = Colors.blue.withOpacity(0.2);
                  break;
                case 'holiday':
                  backgroundColor = Colors.purple.withOpacity(0.2);
                  break;
                default:
                  backgroundColor = isToday
                      ? const Color(0xFF75985E).withOpacity(0.2)
                      : Colors.transparent;
              }

              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: backgroundColor,
                ),
                child: Center(
                  child: Text(
                    day.toString(),
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 14.sp,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.normal,
                      color: isToday ? const Color(0xFF75985E) : Colors.black87,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _prevMonth() {
    setState(() {
      if (currentMonth == 1) {
        currentMonth = 12;
        currentYear--;
      } else {
        currentMonth--;
      }
      daysInMonth = DateUtils.getDaysInMonth(currentYear, currentMonth);
      _fetchEmployeeSalaryData();
    });
  }

  void _nextMonth() {
    setState(() {
      if (currentMonth == 12) {
        currentMonth = 1;
        currentYear++;
      } else {
        currentMonth++;
      }
      daysInMonth = DateUtils.getDaysInMonth(currentYear, currentMonth);
      _fetchEmployeeSalaryData();
    });
  }
}
