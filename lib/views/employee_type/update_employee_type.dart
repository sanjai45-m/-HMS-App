import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/employeetype/employee_type_list_model.dart';
import '../../models/employeetype/update_employee_type_model.dart';
import '../../providers/employeetype/update_employee_type_provider.dart';
import '../../widgets/new_label_fields.dart';

class UpdateEmployeeType extends StatefulWidget {
  final EmployeeTypeItem employeeType;

  const UpdateEmployeeType({super.key, required this.employeeType});

  @override
  State<UpdateEmployeeType> createState() => _UpdateEmployeeTypeState();
}

class _UpdateEmployeeTypeState extends State<UpdateEmployeeType> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  bool isActive = true;

  @override
  void initState() {
    super.initState();
    final emp = widget.employeeType;
    nameController = TextEditingController(text: emp.employeeType);
    descriptionController = TextEditingController(text: emp.description);
    isActive = emp.status;
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        final provider = context.watch<UpdateEmployeeTypeProvider>();
        final emp = widget.employeeType;
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            appBar: GradientAppBar(title: "Update Employee Type"),
            backgroundColor: const Color(0xFFF4F5F4),
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Update the existing employee type details below.",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Column(
                      children: [
                        buildHypenLabeledField(
                          "Employee Type Name",
                          "--Enter--",
                          controller: nameController,
                          hintImagePath: "assets/images/role_manage.png",
                          isRequired: true,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]")),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        buildCommonDescriptionField(
                          controller: descriptionController,
                          label: "Description",
                          hint:
                              "Eg: Full-time staff with monthly salary and benefits",
                          isRequired: false,
                          maxlines: 3,
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RichText(
                                text: TextSpan(
                                  text: 'Employee Type Status ',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xff474747),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: isActive
                                          ? '(Active)'
                                          : '(Inactive)',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                        color: isActive
                                            ? const Color(0xFF0CB417)
                                            : const Color(0xFFF82929),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Transform.scale(
                                scale: 0.7,
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: SwitchTheme(
                                    data: SwitchThemeData(
                                      thumbColor: MaterialStateProperty.all(
                                        Colors.white,
                                      ),
                                      trackColor:
                                          MaterialStateProperty.resolveWith<
                                            Color
                                          >((states) {
                                            return states.contains(
                                                  MaterialState.selected,
                                                )
                                                ? const Color(0xFF75985E)
                                                : const Color(0xFFE0E0E0);
                                          }),
                                      trackOutlineColor:
                                          WidgetStateProperty.all(
                                            Colors.transparent,
                                          ),
                                      trackOutlineWidth:
                                          WidgetStateProperty.all(0.0),
                                    ),
                                    child: Switch(
                                      value: isActive,
                                      onChanged: (value) {
                                        setState(() {
                                          isActive = value;
                                        });
                                      },
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.padded,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                height: 60.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 2,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    height: isTablet ? 30.h : 33.h,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: ElevatedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () => _updateEmployeeType(provider, emp),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff567A3F),
                        minimumSize: Size(double.infinity, 50.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: provider.isLoading
                          ? SizedBox(
                              height: 18.h,
                              width: 18.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              "Save Changes",
                              style: TextStyle(
                                fontSize:  isTablet ? 8.sp :13.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateEmployeeType(
    UpdateEmployeeTypeProvider provider,
    EmployeeTypeItem emp,
  ) async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ToastService.showError(context, "Please enter Employee Type Name");

      return;
    }
    final desc = descriptionController.text.trim();
    final updateModel = UpdateEmployeeTypeModel(
      employeeTypeId: emp.employeeTypeId,
      employeeType: name,
      description: desc,
      status: isActive,
      branchId: emp.branchId,
    );

    final success = await provider.updateEmployeeType(updateModel);
    if (success) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? "Employee Type updated successfully!",
      );

      Navigator.pop(context, true);
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? "Failed to update Employee Type",
      );
    }
  }
}
