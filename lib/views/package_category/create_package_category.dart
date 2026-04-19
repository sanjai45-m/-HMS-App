import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/providers/package_category/create_package_category_provider.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../widgets/new_label_fields.dart';

class CreatePackageCategory extends StatefulWidget {
  const CreatePackageCategory({super.key});

  @override
  State<CreatePackageCategory> createState() => _CreatePackageCategoryState();
}

class _CreatePackageCategoryState extends State<CreatePackageCategory> {
  late TextEditingController packageNameController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    packageNameController = TextEditingController();
    descriptionController = TextEditingController();


    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<CreatePackageCategoryProvider>(
        context,
        listen: false,
      );
      provider.clearMessages();
    });
  }

  @override
  void dispose() {
    packageNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createPackageCategory() async {
    if (packageNameController.text.isEmpty) {
      ToastService.showError(context,'Please enter package category name');
      return;
    }



    FocusScope.of(context).unfocus();

    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final provider = Provider.of<CreatePackageCategoryProvider>(
      context,
      listen: false,
    );

    final success = await provider.createPackageCategory(
      packageCategoryName: packageNameController.text.trim(),
      description: descriptionController.text.trim(),
      branchId: int.parse(branchProvider.selectedBranchId!),
    );

    if (success && mounted) {
      ToastService.showSuccess(context,'Package category created successfully!');
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      });
    } else if (mounted) {
      ToastService.showError(context,
        provider.errorMessage ?? 'Failed to create package category',
      );
    }
  }

  void _showSuccessToast(String message) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20.r),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E8D44),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        duration: const Duration(seconds: 3),
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  void _showErrorToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white, size: 20.r),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 12.sp, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFD92D20),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        duration: const Duration(seconds: 4),
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  bool _canSave() {
    return packageNameController.text.isNotEmpty ;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CreatePackageCategoryProvider>(
      builder: (context, provider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            return GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Scaffold(
                appBar: GradientAppBar(title: "Add New Package Category"),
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
                        "Add a new service category to organize your services better.",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              buildHypenLabeledField(
                                "Package Category",
                                "--Enter Package Name--",
                                controller: packageNameController,
                                isRequired: true,
                                hintImagePath: "assets/images/package_icon.png",
                              ),
                              SizedBox(height: 8.h),
                              buildCommonDescriptionField(
                                controller: descriptionController,
                                label: "Description",
                                hint:
                                    "Eg: Spiritual journeys and religious site visit",
                                isRequired: false,
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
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
                        height:  isTablet ? 30.h :33.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: ElevatedButton(
                          onPressed: (_canSave() && !provider.isLoading)
                              ? _createPackageCategory
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (_canSave() && !provider.isLoading)
                                ? const Color(0xff75985E)
                                : Colors.grey,
                            minimumSize: Size(double.infinity, 50.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: provider.isLoading
                              ? SizedBox(
                                  width: 20.r,
                                  height: 20.r,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  'Save Package Category',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: Colors.white,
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
}
