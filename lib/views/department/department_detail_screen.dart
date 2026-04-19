import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/department/edit_department_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';

import '../../models/department/getall_department_model.dart';
import 'department_management.dart';

class DepartmentDetailScreen extends StatelessWidget {
  final Department department;
  final bool canEditAndDelete;

  const DepartmentDetailScreen({
    super.key,
    required this.department,
    required this.canEditAndDelete,
  });

  void _showDeleteDepartmentBottomSheet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      isScrollControlled: true,
      builder: (context) {
        final bool isTablet = MediaQuery.of(context).size.width > 600;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.sp),
                  topRight: Radius.circular(8.sp),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.05,
                vertical: height * 0.01,
              ).copyWith(top: height * 0.01 + (width * 0.12 / 3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    "Delete Department",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: height * 0.02),

                  // Description
                  Text(
                    "Are you sure you want to delete this Department? This action cannot be undone.",
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: height * 0.04),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE6E6E6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.012,
                            ),
                          ),
                          child: const Text(
                            "No, Keep",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: width * 0.04),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            //_handleDeleteDepartment(context);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD11A2A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.012,
                            ),
                          ),
                          child: const Text(
                            "Yes, Delete",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.02),
                ],
              ),
            ),
            // Close button
            Positioned(
              top: -(width * 0.32 / 2),
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: isTablet ? 28.w : width * 0.12,
                  height: isTablet ? 28.w : width * 0.12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4A4A4A),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: isTablet ? 15.sp : 24,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // void _handleDeleteDepartment(BuildContext context) async {
  //   final provider = Provider.of<GetAllDepartmentsProvider>(context, listen: false);
  //
  //   final success = await provider.deleteDepartment(department.departmentId);
  //
  //   if (success) {
  //     Navigator.pop(context); // Go back to list
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text("${department.department} deleted successfully"),
  //         backgroundColor: const Color(0xFF4CAF50),
  //       ),
  //     );
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(provider.errorMessage ?? "Failed to delete department"),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }

  Widget _labelText(String text, {bool isTablet = false}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 13.sp,
        color: const Color(0xFF38393D),
      ),
    );
  }

  Widget _valueText(String text, {bool isTablet = false}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _statusChip(bool active, {bool isTablet = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF4FFF1) : const Color(0xFFF8EAEA),
        border: active ? Border.all(color: const Color(0xFFD7F2CD)) : null,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        active ? "Active" : "Inactive",
        style: TextStyle(
          color: active ? const Color(0xFF1FA155) : const Color(0xFFD11A2A),
          fontSize: isTablet ? 8.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value, {bool isTablet = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelText(label, isTablet: isTablet),
        SizedBox(height: 6.h),
        _valueText(value, isTablet: isTablet),
      ],
    );
  }

  Widget _highlightedDateBlock(
    String label,
    String value, {
    bool isTablet = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 13.sp,
            color: Colors.black54,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DepartmentManagementScreen(),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),

        appBar: GradientAppBar(
          title: "Department Details",
          onBack: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (context)=>DepartmentManagementScreen()));
          },
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(color: Colors.white),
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
                                  department.department,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                                //SizedBox(height: 6.h),
                                // Text(
                                //   "Code: ${department.departmentCode ?? 'N/A'}",
                                //   style: TextStyle(
                                //     fontSize: isTablet ? 8.sp : 12.sp,
                                //     color: const Color(0xFF38393D),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          if (canEditAndDelete)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditDepartmentScreen(
                                      departmentid: department.departmentId,
                                      departmentName: department.department,
                                      description: department.description,
                                      status: department.status,
                                      contactNumber: department.contactNumber
                                          .toString(),
                                      email: department.email,
                                      department: department,
                                      canEditAndDelete: canEditAndDelete,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: isTablet ? 4.h : 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECF0FF),
                                  borderRadius: BorderRadius.circular(5.r),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/edit_purple.png',
                                      width: isTablet ? 12.w : 16.w,
                                      height: isTablet ? 12.h : 16.h,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.edit_outlined,
                                        color: const Color(0xFF475CB2),
                                        size: 16.sp,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      "Edit",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF475CB2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          SizedBox(width: 10.w),
                        ],
                      ),
                    ),

                    SizedBox(height: 2.h),
                    const Divider(color: Color(0xFFE0E0E0), height: 1),

                    SizedBox(height: 8.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (department.description.isNotEmpty)
                            _infoBlock(
                              "Description",
                              department.description,
                              isTablet: isTablet,
                            ),
                          SizedBox(height: 14.h),

                          _infoBlock(
                            "Branch",
                            department.branchName,
                            isTablet: isTablet,
                          ),
                          SizedBox(height: 14.h),
                          if (department.contactNumber != null)
                            _infoBlock(
                              "Contact Number",
                              department.contactNumber.toString(),
                              isTablet: isTablet,
                            ),
                          if (department.contactNumber != null)
                            SizedBox(height: 14.h),

                          if (department.email != null)
                            _infoBlock(
                              "Email",
                              department.email!,
                              isTablet: isTablet,
                            ),
                          if (department.email != null) SizedBox(height: 14.h),

                          _labelText("Status", isTablet: isTablet),
                          SizedBox(height: 8.h),
                          _statusChip(department.status, isTablet: isTablet),
                         // SizedBox(height: 18.h),

                          // Row(
                          //   children: [
                          //     Expanded(
                          //       child: _highlightedDateBlock(
                          //         "Department ID",
                          //         department.departmentId.toString(),
                          //         isTablet: isTablet,
                          //       ),
                          //     ),
                          //     SizedBox(width: width * 0.06),
                          //     Expanded(
                          //       child: _highlightedDateBlock(
                          //         "Branch ID",
                          //         department.branchId.toString(),
                          //         isTablet: isTablet,
                          //       ),
                          //     ),
                          //   ],
                          // ),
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
      ),
    );
  }
}
