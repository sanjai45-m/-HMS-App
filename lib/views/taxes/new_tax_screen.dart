import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/providers/tax/tax_provider_with_pagination.dart';
import 'package:hms_backoffice/views/taxes/percentage_input_formatter.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../../providers/tax/create_tax_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class NewTaxScreen extends StatefulWidget {
  const NewTaxScreen({super.key});

  @override
  State<NewTaxScreen> createState() => _NewTaxScreenState();
}

class _NewTaxScreenState extends State<NewTaxScreen> {
  final _nameController = TextEditingController();
  final _percentageController = TextEditingController();
  final _descController = TextEditingController();
  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void dispose() {
    _nameController.dispose();
    _percentageController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveTax() async {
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
    final provider = Provider.of<CreateTaxProvider>(context, listen: false);

    try {
      final success = await provider.createTax(
        taxName: _nameController.text.trim(),
        description: _descController.text.trim(),
        percentage: percentage,
        branchId: int.parse(branchProvider.selectedBranchId!),
      );

      if (mounted) {
        if (success) {
          _showSuccessToast(
            provider.successMessage ?? 'Tax created successfully',
          );
          final taxProvider = Provider.of<TaxProvider>(context, listen: false);
          taxProvider.fetchTaxes(context: context);

          Navigator.pop(context);
        } else {
          _showErrorToast(provider.errorMessage ?? 'Failed to create tax');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorToast('An error occurred while creating tax: $e');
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
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E8D44),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        duration: const Duration(seconds: 2),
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
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFD92D20),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        duration: const Duration(seconds: 2),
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
              final bool isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;
              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  backgroundColor: const Color(0xFFF4F5F4),
                  appBar: const GradientAppBar(
                    title: "Add New Tax",
                  ),
                  body: SafeArea(
                    bottom: false,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Define room-wise tax rules and rates to maintain transparent and compliant pricing for every booking.",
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
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 18.h,
                            ),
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
                                  inputFormatters: [PercentageInputFormatter()],
                                  controller: _percentageController,
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  iconPath: 'assets/images/percent_icon.png',
                                  isRequired: true,
                                ),
                                SizedBox(height: 12.h),
                                buildCommonDescriptionField(
                                  controller: _descController,
                                  label: "Description",
                                  hint:
                                      "Standard GST applicable on room and restaurant bills.",
                                  isRequired: false,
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
                                height: 35.h,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF75985E,
                                  ).withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                alignment: Alignment.center,
                                child: SizedBox(
                                  height: 20.h,
                                  width: 20.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : GestureDetector(
                                onTap: _saveTax,
                                child: Container(
                                  height: isTablet ? 30.h : 35.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF567A3F),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Save Tax",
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
