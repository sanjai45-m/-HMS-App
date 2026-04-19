import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/employee_type/update_employee_type.dart';
import '../../core/utils/helpers.dart';
import '../../models/employeetype/employee_type_list_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class EmployeeTypeDetailsScreen extends StatelessWidget {
  final EmployeeTypeItem employeeType;
  final bool canEditAndDelete;

  const EmployeeTypeDetailsScreen({super.key, required this.employeeType,required this.canEditAndDelete,});

  Widget _labelText(String text) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Text(
      text,
      style: TextStyle(fontSize: isTablet ? 8.sp :12.sp, color: const Color(0xFF4B5563)),
    );
  }

  Widget _valueText(String text) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Text( text,
      style: TextStyle(fontSize:isTablet ? 8.sp : 12.sp, color: Color(0xff000000), fontWeight: FontWeight.w500),
    );
  }

  Widget _statusChip(bool active) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF4FFF1) : const Color(0xFFF8EAEA),
        border: active ? Border.all(color: const Color(0xFFD7F2CD)) : null,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        active ? "Active" : "Inactive",
        style: TextStyle(
          color: active ? const Color(0xFF1FA155) : const Color(0xFFD11A2A),
          fontSize:  isTablet ? 8.sp :11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelText(label),
        SizedBox(height: 3.h),
        _valueText(value),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(title: "Employee Type Details"),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(width * 0.04),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                employeeType.employeeType,
                                style: TextStyle(fontSize:isTablet ? 8.sp : 13.sp, fontWeight: FontWeight.w700, color: Colors.black87),
                              ),
                              SizedBox(height: 4.h),
                              RichText(
                                text: TextSpan(
                                  text: 'Branch: ',
                                  style: TextStyle(
                                    fontSize:isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF6B6E7B),
                                    fontWeight: FontWeight.w400,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: employeeType.branchName,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp :12.sp,
                                        color: const Color(0xFF6B6E7B),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              )

                            ],
                          ),
                        ),
                        if (canEditAndDelete)
                        GestureDetector(
                          onTap: () async {
                            final result = await  pushFast(context,  UpdateEmployeeType(employeeType: employeeType), ms: 100);
                            if (result == true) {
                              Navigator.pop(context, true);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECF0FF),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: Row(
                              children: [
                                Image.asset('assets/images/edit_purple.png', width:isTablet ? 10.w :14.w, height: isTablet ? 10.h : 14.h),
                                SizedBox(width: 4.w),
                                Text(
                                  "Edit",
                                  style: TextStyle(fontSize: isTablet ? 7.sp : 10.sp,fontWeight: FontWeight.w600, color: const Color(0xFF475CB2)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: const Color(0xFFEDEDED), height: 0.001.h),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoBlock(
                          "Description:",
                          (employeeType.description == null || employeeType.description!.trim().isEmpty)
                              ? "N/A"
                              : employeeType.description!,
                        ),
                        SizedBox(height: 10.h),
                        _labelText("Status"),
                        SizedBox(height: 6.h),
                        _statusChip(employeeType.status),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Expanded(
                              child: _highlightedDateBlock(
                                "Created On",
                                formatDateTime(employeeType.createdDate,)
                              ),
                            ),
                            SizedBox(width: width * 0.06),
                            Expanded(child: _highlightedDateBlock("Last Updated On", formatDateTime(employeeType.updatedDate,) ?? "")),
                          ],
                        ),
                        SizedBox(height: height * 0.02),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _highlightedDateBlock(String label, String value) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (value.isEmpty) {
      return SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Color(0xff4B5563))),
        SizedBox(height: 3.h),
        Text(value, style: TextStyle(fontSize:  isTablet ? 8.sp :12.sp, color: Color(0xff000000), fontWeight: FontWeight.w600)),
      ],
    );
  }
}
