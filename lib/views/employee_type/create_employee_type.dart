import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/employeetype/create_employee_type_model.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/employeetype/create_employeetype_provider.dart';
import '../../widgets/new_label_fields.dart';

class CreateEmployeeType extends StatefulWidget {
  const CreateEmployeeType({super.key});

  @override
  State<CreateEmployeeType> createState() => _CreateEmployeeTypeState();
}

class _CreateEmployeeTypeState extends State<CreateEmployeeType> {
  late TextEditingController employeeTypeNameController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    employeeTypeNameController = TextEditingController();
    descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    employeeTypeNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        return Consumer<CreateEmployeeTypeProvider>(
          builder: (context, provider, _) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Scaffold(
                appBar: GradientAppBar(title: "Add New Employee Type"),
                backgroundColor: const Color(0xFFF4F5F4),
                body: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Define a category to classify employees for payroll and access management.",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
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
                              controller: employeeTypeNameController,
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
                              hint: "Eg: Full-time staff with monthly salary and benefits",
                              isRequired: false,
                              maxlines: 3,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: SafeArea(
                  child: Container(
                    height: isTablet ? 50.h :  60.h,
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
                        height: isTablet ? 30.h :33.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: ElevatedButton(
                          onPressed: provider.isLoading
                              ? null
                              : () => _saveEmployeeType(provider),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff567A3F),
                            minimumSize: Size(double.infinity, 50.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Text(
                            'Save Employee Type',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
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
      },
    );
  }

  Future<void> _saveEmployeeType(CreateEmployeeTypeProvider provider) async {
    final name = employeeTypeNameController.text.trim();
    final desc = descriptionController.text.trim();

    if (name.isEmpty) {
      ToastService.showError(context, "Please enter Employee Type Name");
      return;
    }

    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final branchId = int.tryParse(
      selectedBranchProvider.selectedBranchId ?? '',
    );

    if (branchId == null) {
      ToastService.showError(context, "Please select a branch before creating an employee type.",
      );

      return;
    }

    final model = CreateEmployeeTypeModel(
      employeeType: name,
      description: desc,
      branchId: branchId,
    );

    final success = await provider.createEmployeeType(model);

    if (success) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? "Employee Type Created Successfully!",
      );

      Navigator.pop(context, true);
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? "Failed to Create Employee Type.",
      );
    }
  }
}
