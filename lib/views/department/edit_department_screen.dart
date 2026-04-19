import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/views/department/department_detail_screen.dart';
import 'package:hms_backoffice/views/department/department_management.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/department/getall_department_model.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/department/create_department_provider.dart';
import '../../providers/department/getall_departments_Provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class EditDepartmentScreen extends StatefulWidget {
  final Department department;

  final int departmentid;
  final String departmentName;
  final String description;
  final bool status;
  final String? contactNumber;
  final String? email;
  final bool canEditAndDelete;

  const EditDepartmentScreen({
    super.key,
    required this.departmentid,
    required this.departmentName,
    required this.description,
    required this.status,
    this.contactNumber,
    this.email,
    required this.department,
    required this.canEditAndDelete,
  });

  @override
  State<EditDepartmentScreen> createState() => _EditDepartmentScreenState();
}

class _EditDepartmentScreenState extends State<EditDepartmentScreen> {
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool departmentstatus = true;

  @override
  void initState() {
    _nameController.text = widget.departmentName ?? '';
    _contactController.text = widget.contactNumber ?? '';
    _emailController.text = widget.email ?? '';
    _descriptionController.text = widget.description ?? '';
    departmentstatus = widget.status;
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveDepartment(BuildContext context) async {
    final createProvider = Provider.of<CreateDepartmentProvider>(
      context,
      listen: false,
    );
    final departmentlistprovider = Provider.of<GetAllDepartmentsProvider>(
      context,
      listen: false,
    );


    final validationError = createProvider.validateDepartmentData(
      departmentName: _nameController.text.trim(),
      contactNumber: _contactController.text.trim(),
      email: _emailController.text.trim(),
    );
    if (validationError != null) {
      ToastService.showError(context, validationError);

      return;
    }

    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    try {
      final success = await createProvider.updateDepartment(
        departmentId: widget.departmentid,
        departmentName: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        branchId: int.tryParse(selectedBranchProvider.selectedBranchId ?? '') ?? 0,
        contactNumber: int.tryParse(_contactController.text.trim()) ?? 0,
        email: _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        context: context,
        status: departmentstatus,
      );

      if (success) {
        ToastService.showSuccess(context, "Department updated successfully!");

        _clearForm();

        await Future.delayed(const Duration(milliseconds: 1500));

        await departmentlistprovider.fetchDepartments(context: context);


        if (mounted) {
          pushAndRemoveUntilFast(
            context,
            DepartmentManagementScreen(),
            (route) => route.isFirst,
            ms: 100,
          );
        }
      } else {
        ToastService.showError(context, "${createProvider.errorMessage}");
      }
    } catch (e) {
      ToastService.showError(context, "An error occurred: $e");
    }
  }

  void _clearForm() {
    _nameController.clear();
    _contactController.clear();
    _emailController.clear();
    _descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF75985E);
    final isTablet =
        getDeviceType(MediaQuery.of(context).size) == DeviceScreenType.tablet;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DepartmentDetailScreen(department: widget.department,canEditAndDelete: widget.canEditAndDelete,),
            ),
          );
        }
      },
      child: Consumer<CreateDepartmentProvider>(
        builder: (context, createProvider, child) {
          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),

            appBar: GradientAppBar(
              title: "Edit Department",
              onBack: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      DepartmentDetailScreen(department: widget.department,canEditAndDelete: widget.canEditAndDelete,),
                ),
              ),
            ),

            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Define a category to classify employees for payroll and access management.",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF4F4F4F),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      children: [
                        _buildRowField(
                          iconPath: 'assets/images/other_icon.png',
                          label: "Department Name",
                          controller: _nameController,
                          hint: "Enter department name",
                          isRequired: true,
                          isTablet: isTablet,
                        ),
                        // SizedBox(height: 6.h),
                        // _buildRowField(
                        //   iconPath: 'assets/images/branch_code.png',
                        //   label: "Department Code",
                        //   controller: _codeController,
                        //   hint: "Enter department code",
                        //   isRequired: true,
                        //   isTablet: isTablet,
                        // ),
                        SizedBox(height: 6.h),
                        _buildRowField(
                          iconPath: 'assets/images/phone_icon.png',
                          label: "Contact Number",
                          controller: _contactController,
                          hint: "Enter contact number",
                          keyboardType: TextInputType.phone,
                          isRequired: true,
                          isTablet: isTablet,
                        ),
                        SizedBox(height: 6.h),
                        _buildRowField(
                          iconPath: 'assets/images/email_icons.png',
                          label: "Email ID",
                          controller: _emailController,
                          hint: "Enter email address",
                          keyboardType: TextInputType.emailAddress,
                          isRequired: true,
                          isTablet: isTablet,
                        ),
                        SizedBox(height: 14.h),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Text(
                                "Description ",
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF333333),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F9F9),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          child: TextField(
                            controller: _descriptionController,
                            maxLines: 3,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  color: const Color(0xFF2E2E2E),
                                ),
                            decoration: InputDecoration(
                              hintText:
                                  "Eg: Full-time staff with monthly salary and benefits",
                              hintStyle: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: const Color(0xFF9E9E9E),
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Image.asset(
                              "assets/images/status.png",
                              width: isTablet ? 12.w : 22.w,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                "Status",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: departmentstatus,
                                activeColor: Colors.white,
                                activeTrackColor: const Color.fromARGB(
                                  255,
                                  14,
                                  105,
                                  240,
                                ),
                                inactiveThumbColor: const Color.fromARGB(
                                  255,
                                  173,
                                  163,
                                  163,
                                ),
                                inactiveTrackColor: const Color(0xFFE0E0E0),
                                trackOutlineColor: WidgetStateProperty.all(
                                  Colors.transparent,
                                ),
                                splashRadius: 0,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: (v) =>
                                    setState(() => departmentstatus = v),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),

            bottomNavigationBar: Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: isTablet ? 28.h : 33.h,
                  child: ElevatedButton(
                    onPressed: createProvider.isLoading
                        ? null
                        : () => _saveDepartment(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    child: createProvider.isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.h,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            "Update Department",
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRowField({
    required String iconPath,
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool? isRequired = false,
    bool isTablet = false,
    int? length,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            iconPath,
            width: isTablet ? 12.w : 18.w,
            height: isTablet ? 12.h : 18.h,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.no_photography, color: Color(0xFF75985E)),
          ),
          SizedBox(width: 10.w),
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: isTablet ? 90.w : 130.w,
              maxWidth: 160.w,
            ),
            child: Row(
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: const Color(0xFF333333),
                  ),
                ),
                SizedBox(width: 5.w),
                if (isRequired == true) ...[
                  Text(
                    '*',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: const Color(0xffEF4444),
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.right,
              keyboardType: keyboardType,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xFF2E2E2E),
              ),
              maxLength: length,
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF9E9E9E),
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
