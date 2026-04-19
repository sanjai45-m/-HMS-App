import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/providers/tax/tax_provider_with_pagination.dart';
import 'package:hms_backoffice/views/taxes/tax_management_screen.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/helpers.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/tax/update_tax_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../../providers/tax/create_tax_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class UpdateTaxScreen extends StatefulWidget {
  final String taxId;
  final String currentName;
  final String currentPercentage;
  final String currentDescription;
  final bool currentStatus;

  const UpdateTaxScreen({
    super.key,
    required this.taxId,
    required this.currentName,
    required this.currentPercentage,
    required this.currentDescription,
    required this.currentStatus,
  });

  @override
  State<UpdateTaxScreen> createState() => _UpdateTaxScreenState();
}

class _UpdateTaxScreenState extends State<UpdateTaxScreen> {
  final _nameController = TextEditingController();
  final _percentageController = TextEditingController();
  final _descController = TextEditingController();
  late bool isActive;
  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.currentName;
    String percentageValue = widget.currentPercentage.replaceAll('%', '').trim();
    _percentageController.text = percentageValue;
    _descController.text = widget.currentDescription;
    isActive = widget.currentStatus;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _percentageController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _updateTax() async {
    if (_nameController.text.trim().isEmpty) {
      _showErrorToast('Please enter tax name');
      return;
    }

    if (_percentageController.text.trim().isEmpty) {
      _showErrorToast('Please enter percentage');
      return;
    }

    final percentage = double.tryParse(_percentageController.text.trim());
    if (percentage == null) {
      _showErrorToast('Please enter a valid percentage');
      return;
    }

    FocusScope.of(context).unfocus();

    final branchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    final provider = Provider.of<UpdateTaxProvider>(context, listen: false);

    try {
      final success = await provider.updateTax(
        taxId: widget.taxId,
        taxName: _nameController.text.trim(),
        description: _descController.text.trim(),
        percentage: percentage,
        status: isActive, // Add status to the update call
        branchId: int.parse(branchProvider.selectedBranchId!),
      );

      if (mounted) {
        if (success != null) {
          _showSuccessToast(provider.successMessage ?? 'Tax updated successfully');
          final taxProvider = Provider.of<TaxProvider>(
            context,
            listen: false,
          );
          taxProvider.fetchTaxes(context: context);
          Navigator.of(context).popUntil((route) => route.isFirst);
          pushFast(context, TaxManagementScreen(), ms: 100);
        } else {
          _showErrorToast(
            provider.errorMessage ?? 'Failed to update tax',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorToast('An error occurred while updating tax: $e');
      }
    }
  }

  void _showSuccessToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20.r),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize:isTablet ? 8.sp :  12.sp, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E8D44),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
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
                style: TextStyle(fontSize:isTablet ? 8.sp : 12.sp, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFD92D20),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CreateTaxProvider(),
      child: Consumer<CreateTaxProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet = sizingInfo.isTablet;

              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  backgroundColor: const Color(0xFFF4F5F4),
                  appBar: const GradientAppBar(
                    title: "Update Tax",
                  ),
                  body: SafeArea(
                    bottom: false,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 18.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Update room-wise tax rules and rates to maintain transparent and compliant pricing for every booking.",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xFF383A41),
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildLabelFieldWithIcon(
                                  label: "Tax Name",
                                  hint: "--Enter Tax Name--",
                                  controller: _nameController,
                                  iconPath: 'assets/images/tag_icon.png',
                                  isRequired: true,
                                ),
                                SizedBox(height: 12.h),
                                buildLabelFieldWithIcon(
                                  label: "Percentage",
                                  hint: "--Enter--",
                                  controller: _percentageController,
                                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                                  iconPath: 'assets/images/percent_icon.png',
                                  isRequired: true,
                                ),
                                SizedBox(height: 12.h),
                                buildCommonDescriptionField(
                                  controller: _descController,
                                  label: "Description",
                                  hint: "Standard GST applicable on room and restaurant bills.",
                                  isRequired: false,
                                ),
                                SizedBox(height: 12.h),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          text: 'Tax Status ',
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 13.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xff474747),
                                          ),
                                          children: [
                                            TextSpan(
                                              text: isActive ? '(Active)' : '(Inactive)',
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
                                              thumbColor: MaterialStateProperty.all(Colors.white),
                                              trackColor: MaterialStateProperty.resolveWith<Color>((states) {
                                                return states.contains(MaterialState.selected)
                                                    ? const Color(0xFF75985E)
                                                    : const Color(0xFFE0E0E0);
                                              }),
                                              trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
                                              trackOutlineWidth: MaterialStateProperty.all(0.0),
                                            ),
                                            child: Switch(
                                              value: isActive,
                                              onChanged: (value) {
                                                setState(() {
                                                  isActive = value;
                                                });
                                              },
                                              materialTapTargetSize: MaterialTapTargetSize.padded,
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
                  bottomNavigationBar: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        const BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 32,
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
                        child: provider.isLoading
                            ? Container(
                          height: isTablet ? 28.h : 35.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF75985E).withOpacity(0.7),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          alignment: Alignment.center,
                          child: SizedBox(
                            height: isTablet ? 14.h : 20.h,
                            width: isTablet ? 14.h : 20.h,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                            : GestureDetector(
                          onTap: _updateTax,
                          child: Container(
                            height: isTablet ? 28.h : 35.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFF75985E),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Update Tax",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 8.sp : 13.sp,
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
      ),
    );
  }
}