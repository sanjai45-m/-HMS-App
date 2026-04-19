import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../../providers/package_category/update_package_category_provider.dart';
import '../../providers/package_category/package_category_provider.dart';

class PackageCategoryModel {
  String id;
  String name;
  String? category;
  String? description;
  bool status;

  PackageCategoryModel({
    required this.id,
    required this.name,
    this.category,
    this.description,
    required this.status,
  });
}

class UpdatePackageCategory extends StatefulWidget {
  final PackageCategoryModel initialData;
  final void Function(PackageCategoryModel updated)? onUpdate;

  const UpdatePackageCategory({
    super.key,
    required this.initialData,
    this.onUpdate,
  });

  @override
  State<UpdatePackageCategory> createState() => _UpdatePackageCategoryState();
}

class _UpdatePackageCategoryState extends State<UpdatePackageCategory> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController packageNameController;
  late TextEditingController descriptionController;
  String? selectedCategory;
  late bool isActive;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    packageNameController = TextEditingController(
      text: widget.initialData.name,
    );
    descriptionController = TextEditingController(
      text: widget.initialData.description ?? '',
    );
    selectedCategory = widget.initialData.category;
    isActive = widget.initialData.status;
  }

  @override
  void dispose() {
    packageNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _updateCategory() async {
    if (!_formKey.currentState!.validate()) return;

    final String digitsOnly = widget.initialData.id.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final int packageCategoryId = int.tryParse(digitsOnly) ?? 0;

    if (packageCategoryId == 0) {
      ToastService.showError(context, 'Invalid package category id');

      return;
    }
    if (packageNameController.text.isEmpty) {
      ToastService.showError(context,'Please enter package category name');
      return;
    }


    final updateProvider = Provider.of<UpdatePackageCategoryProvider>(
      context,
      listen: false,
    );
    final packageCategoryProvider = Provider.of<PackageCategoryProvider>(
      context,
      listen: false,
    );

    setState(() => _submitting = true);

    try {
      final branchProvider = Provider.of<SelectedBranchProvider>(
        context,
        listen: false,
      );
      final response = await updateProvider.updatePackageCategory(
        packageCategoryId: packageCategoryId,
        packageCategoryName: packageNameController.text.trim(),
        description: descriptionController.text.trim(),
        branchId: int.parse(branchProvider.selectedBranchId!),
        status: isActive,
      );

      if (response != null && response['success'] == true) {
        if (!mounted) return;
        ToastService.showSuccess(
          context,
          response['message'] ?? 'Package category updated successfully',
        );

        if (widget.onUpdate != null) {
          final updatedModel = PackageCategoryModel(
            id: widget.initialData.id,
            name: packageNameController.text.trim(),
            category: selectedCategory,
            description: descriptionController.text.trim().isEmpty
                ? null
                : descriptionController.text.trim(),
            status: isActive, // Include status in updated model
          );
          widget.onUpdate!(updatedModel);
        }
        await packageCategoryProvider.fetchPackageCategories(context: context);

        if (mounted) Navigator.of(context).pop();
        Navigator.of(context).pop();
      } else {
        ToastService.showError(context, response?['message'] ?? 'Failed to update package category',);
      }
    } catch (e) {
      ToastService.showError(context, 'An error occurred: $e');

    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          appBar: GradientAppBar(title: "Update Package Category"),
          backgroundColor: const Color(0xFFF4F5F4),
          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Update the package category details below and press Update when finished.",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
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
                                  text: 'Package Category Status ',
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
                                      trackOutlineColor: MaterialStateProperty.all(
                                        Colors.transparent,
                                      ), // Fixed: Changed WidgetStateProperty to MaterialStateProperty
                                      trackOutlineWidth: MaterialStateProperty.all(
                                        0.0,
                                      ), // Fixed: Changed WidgetStateProperty to MaterialStateProperty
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
          ),

          bottomNavigationBar: SafeArea(
            child: Container(
              height: 50.h,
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
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _updateCategory,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff75985E),
                          minimumSize: Size(double.infinity, 40.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: _submitting
                            ? SizedBox(
                                height : isTablet ? 16.h : 20.h,
                                width : isTablet ? 16.w : 20.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                'Update Package Category',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
