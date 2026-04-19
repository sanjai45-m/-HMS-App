import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/payroll/payroll_provider.dart';
import 'employeement_attendance_page.dart';

class StaffAttendancePayrollScreen extends StatefulWidget {
  final bool canEditAndDelete;

  const StaffAttendancePayrollScreen({
    super.key,
    required this.canEditAndDelete,
  });

  @override
  State<StaffAttendancePayrollScreen> createState() =>
      _StaffAttendancePayrollScreenState();
}

class _StaffAttendancePayrollScreenState
    extends State<StaffAttendancePayrollScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PayrollProvider>(context, listen: false);
      provider.fetchPayrollSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<PayrollProvider>(
        builder: (context, provider, child) {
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
                      provider.fetchPayrollSummary();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final employees = provider.employees;

          return Column(
            children: [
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
                      "Pending Amount",
                      "₹${NumberFormat("#,##0.00", "en_IN").format(provider.totalPendingAmount)}",
                      width,
                    ),
                    _buildInfoCard(
                      "Current Month Payable",
                      "₹${NumberFormat("#,##0.00", "en_IN").format(provider.totalCurrentMonthPayable)}",
                      width,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: height * 0.015,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Payroll Record",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              // Payroll List
              Expanded(
                child: employees.isEmpty
                    ? Center(
                        child: Text(
                          'No payroll data found',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: employees.length,
                        separatorBuilder: (_, __) => SizedBox(height: 5.h),
                        itemBuilder: (context, index) {
                          final emp = employees[index];
                          return GestureDetector(
                            onTap: () {
                              widget.canEditAndDelete
                                  ? Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EmployeeAttendancePayrollPage(
                                              employeeName: emp.employeeName,
                                              totalPending: emp.pendingAmount,
                                              lastMonthDue: 0.0,
                                              employeeId: emp.employeeId,
                                            ),
                                      ),
                                    )
                                  : null;
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(
                                horizontal: isTablet ? 12.w : 8.w,
                              ),
                              padding: EdgeInsets.symmetric(
                                vertical: isTablet ? 12.h : 10.h,
                                horizontal: isTablet ? 10.w : 8.w,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  isTablet ? 6.r : 8.r,
                                ),
                                color: Colors.white,
                                border: Border.all(color: Color(0xFFF4F4F4)),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Employee Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          emp.employeeName,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black,
                                          ),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        Text(
                                          emp.department,
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 12.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Amount + Info Icon
                                  Row(
                                    children: [
                                      Text(
                                        "₹ ${NumberFormat("#,##0.00", "en_IN").format(emp.currentMonthPayable)}",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: emp.currentMonthPayable > 0
                                              ? Colors.black
                                              : Colors.grey,
                                        ),
                                      ),
                                      SizedBox(width: width * 0.015),
                                      if (emp.currentMonthPayable > 0)
                                        Image.asset(
                                          "assets/images/arrow_red_up.png",
                                          height: 16.h,
                                          width: 16.w,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, double width) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: width * 0.44,
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isTablet ? 5 : 6),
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
              fontSize: isTablet ? 7.sp : width * 0.032,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
