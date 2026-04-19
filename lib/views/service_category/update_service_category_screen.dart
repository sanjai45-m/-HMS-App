import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/service_category/update_category_model.dart';
import 'package:hms_backoffice/providers/service_category/service_category_provider.dart';
import 'package:hms_backoffice/views/service_category/service_category_main_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/service_category/service_category_model_response.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/service_category/create_service_category_provider.dart';
import '../../providers/service_category/update_category_provider.dart';
import '../../widgets/new_label_fields.dart';

class UpdateServiceCategoryScreen extends StatefulWidget {
  final ServiceCategory? serviceCategory;

  const UpdateServiceCategoryScreen({super.key, this.serviceCategory});

  @override
  State<UpdateServiceCategoryScreen> createState() =>
      _UpdateServiceCategoryScreenState();
}

class _UpdateServiceCategoryScreenState
    extends State<UpdateServiceCategoryScreen> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController categoryNameController;
  late TextEditingController categoryCodeController;
  late TextEditingController descriptionController;
  late bool _isActive;

  bool get isEditing => widget.serviceCategory != null;

  @override
  void initState() {
    super.initState();

    categoryNameController = TextEditingController(
      text: widget.serviceCategory?.serviceCategoryName ?? '',
    );
    categoryCodeController = TextEditingController(
      text: widget.serviceCategory?.code ?? '',
    );
    descriptionController = TextEditingController(
      text: widget.serviceCategory?.description ?? '',
    );
    _isActive = widget.serviceCategory?.status ?? true;
  }

  @override
  void dispose() {
    categoryNameController.dispose();
    categoryCodeController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 70);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
    Navigator.of(context).pop();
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

    final updateCategoryProvider = Provider.of<UpdateCategoryProvider>(
      context,
      listen: false,
    );

    final category = UpdateCategoryModel(
      serviceCategoryId: widget.serviceCategory!.serviceCategoryId,
      serviceCategoryName: categoryNameController.text.trim(),
      description: descriptionController.text.trim(),
      //code: categoryCodeController.text.trim(),
      branchId: int.parse(selectedBranchProvider.selectedBranchId!),
      status: _isActive ? true : false,
    );

    final success = await updateCategoryProvider.updateCategory(category);

    if (success && mounted) {
      ToastService.showSuccess(
        context,
        isEditing
            ? "Category updated successfully!"
            : "Category created successfully!",
      );

      // Refresh categories
      final categoryProvider = Provider.of<ServiceCategoryProvider>(
        context,
        listen: false,
      );
      await categoryProvider.fetchServiceCategories(context: context);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const ServiceCategoryMainScreen(),
        ),
        (Route<dynamic> route) => route.isFirst,
      );
    } else if (mounted) {
      _showErrorDialog(
        updateCategoryProvider.errorMessage ??
            'Failed to ${isEditing ? 'update' : 'create'} category',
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
          appBar: GradientAppBar(
            title: isEditing ? "Update Category" : "Add New Category",
          ),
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
                          isEditing
                              ? "Update the category details below."
                              : "Define a category that can be assigned to rooms, services, or packages.",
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
                              SizedBox(height: 8.h),
                              buildCommonDescriptionField(
                                controller: descriptionController,
                                label: "Description",
                                hint:
                                    "Eg: This category contains all food items.",
                                isRequired: false,
                              ),
                              _buildStatusToggleRow(isTablet),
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
            height: isTablet ? 60.h : 60.h,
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
                height: isTablet ? 30.h : 33.h,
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
                              isEditing ? 'Update Category' : 'Save Category',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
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

  Widget _buildStatusToggleRow(bool isTablet) {
    return Row(
      children: [
        Image.asset(
          'assets/images/status.png',
          width: isTablet ? 16.w : 22.w,
          height: isTablet ? 16.h : 22.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                    activeTrackColor: const Color(0xFF2563EB),
                    activeColor: const Color(0xFFFFFFFF),
                    inactiveTrackColor: const Color(0xFFFDEAEA),
                    inactiveThumbColor: const Color(0xFFEB5757),
                    trackOutlineColor: MaterialStateProperty.all(
                      Colors.transparent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
