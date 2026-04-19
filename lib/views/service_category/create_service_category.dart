import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/providers/service_category/service_category_provider.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/service_category/create_category_model.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/service_category/create_service_category_provider.dart';
import '../../widgets/new_label_fields.dart';

class CreateServiceCategory extends StatefulWidget {
  const CreateServiceCategory({super.key});

  @override
  State<CreateServiceCategory> createState() => _CreateServiceCategoryState();
}

class _CreateServiceCategoryState extends State<CreateServiceCategory> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  late TextEditingController categoryNameController;
  late TextEditingController categoryCodeController;
  late TextEditingController descriptionController;


  @override
  void initState() {
    super.initState();
    categoryNameController = TextEditingController();
    categoryCodeController = TextEditingController();
    descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    categoryNameController.dispose();
    categoryCodeController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (categoryNameController.text.trim().isEmpty) {
      _showErrorDialog('Please enter category name');
      return;
    }

    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );

    if (selectedBranchProvider.selectedBranchId == null) {
      _showErrorDialog('Please select a branch first.');
      return;
    }

    final createCategoryProvider = Provider.of<CreateCategoryProvider>(
      context,
      listen: false,
    );

    final category = CreateCategoryModel(
      serviceCategoryName: categoryNameController.text.trim(),
      description: descriptionController.text.trim(),
      //code: categoryCodeController.text.trim(),
      branchId: int.parse(
        selectedBranchProvider.selectedBranchId!,
      ),
    );

    final success = await createCategoryProvider.createCategory(category);

    if (success && mounted) {
      ToastService.showSuccess(context, "Category created successfully!");

      final categoryProvider = Provider.of<ServiceCategoryProvider>(
        context,
        listen: false,
      );
      await categoryProvider.fetchServiceCategories(context: context);

      Navigator.of(context).pop();
    } else if (mounted) {
      _showErrorDialog(
        createCategoryProvider.errorMessage ?? 'Failed to create category',
      );
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    ToastService.showError(context, message);
  }

  void _resetForm() {
    categoryNameController.clear();
    categoryCodeController.clear();
    descriptionController.clear();
    setState(() {
      _profileImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          appBar: GradientAppBar(title: "Add New Category"),
          backgroundColor: Color(0xFFF4F5F4),
          body: Consumer<CreateCategoryProvider>(
            builder: (context, createCategoryProvider, child) {
              return Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Define a category that can be assigned to rooms, services, or packages.",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 10.h,
                          ),
                          child: Column(
                            children: [
                              buildHypenLabeledField(
                                "Category Name",
                                "--Enter Category Name--",
                                controller: categoryNameController,
                                isRequired: true,
                                hintImagePath: "assets/images/amenity_name.png",
                              ),
                              // buildHypenLabeledField(
                              //   "Category Code",
                              //   "--Enter Category Code--",
                              //   controller: categoryCodeController,
                              //   hintImagePath: "assets/images/branch_code.png",
                              // ),
                              SizedBox(height: 10.h),
                              buildCommonDescriptionField(
                                controller: descriptionController,
                                label: "Description",
                                hint:
                                    "Eg: This category contains all food items.",
                                isRequired: false,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (createCategoryProvider.isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          bottomNavigationBar: Container(
            height: isTablet ? 50.h : 60.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  spreadRadius: 0,
                  blurRadius: 2,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Center(
              child: Container(
                height: isTablet ? 30.h : 30.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: ElevatedButton(
                  onPressed: _saveCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff75985E),
                    minimumSize: Size(double.infinity, isTablet ? 40.h : 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Consumer<CreateCategoryProvider>(
                    builder: (context, createCategoryProvider, child) {
                      return createCategoryProvider.isLoading
                          ? SizedBox(
                              width: isTablet ? 16.w : 20.w,
                              height: isTablet ? 16.h : 20.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              'Save Category',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.white,
                              ),
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
