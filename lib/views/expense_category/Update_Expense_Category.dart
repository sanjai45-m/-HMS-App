import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:provider/provider.dart';
import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/expense_category/expense_category_model.dart';
import '../../providers/expense_category/expense_category_provider.dart';
import '../../providers/expense_category/update_expense_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import 'expense_category_screen.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class UpdateExpenseCategoryScreen extends StatefulWidget {
  final ExpenseCategory category;

  const UpdateExpenseCategoryScreen({
    super.key,
    required this.category,
  });

  @override
  State<UpdateExpenseCategoryScreen> createState() =>
      _UpdateExpenseCategoryScreenState();
}

class _UpdateExpenseCategoryScreenState extends State<UpdateExpenseCategoryScreen> {
  final TextEditingController _categoryNameController = TextEditingController();
  final TextEditingController _categoryCodeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UpdateExpenseCategoryProvider>().clearMessages();
    });
  }

  void _initializeForm() {
    _categoryNameController.text = widget.category.expenseCategoryName;
    _descriptionController.text = widget.category.description;
    _isActive = widget.category.status;
  }

  @override
  void dispose() {
    _categoryNameController.dispose();
    _categoryCodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _updateExpenseCategory() async {

    if (_categoryNameController.text.isEmpty) {
      ToastService.showError(context, "Please enter category name");
      return;
    }

    final provider = context.read<UpdateExpenseCategoryProvider>();
    provider.clearMessages();

    final success = await provider.updateExpenseCategory(
      expenseCategoryId: widget.category.expenseCategoryId,
      expenseCategoryName: _categoryNameController.text.trim(),
      description: _descriptionController.text.trim(),
      status: _isActive,
      context: context
    );

    if (success) {
      ToastService.showSuccess(context, provider.successMessage ?? "Category updated successfully");
        final expenseCategoryProvider = Provider.of<ExpenseCategoryProvider>(context, listen: false);
        await expenseCategoryProvider.refreshExpenseCategories();
      pushAndRemoveUntilFast(context, ExpenseCategoryScreen(), (route) => false, ms: 100,);
    }else {
      ToastService.showError(context, provider.errorMessage ?? "Failed to update category");

    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateExpenseCategoryProvider>(
      builder: (context, provider, child) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: GradientAppBar(
                  title: "Update Expense Category",
                  onBack: () => Navigator.pop(context),
                ),
                body: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Update Expense Category",
                            style: TextStyle(
                              fontSize:  isTablet ? 8.sp :13.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF383A41),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            width: 370.w,
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                buildHypenLabeledField(
                                  "Category Name",
                                  "--Enter Category Name--",

                                  controller: _categoryNameController,
                                  hintImagePath: 'assets/images/categoryname.png',
                                  isRequired: true,
                                ),
                                SizedBox(height: 10.h),
                                _buildStatusToggleRow(),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            width: 370.w,
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Description",
                                  style: TextStyle(
                                    fontSize:  isTablet ? 8.sp :12.sp,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    height: 1.4,
                                    color: const Color(0xFF1D1B20),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: TextField(
                                    controller: _descriptionController,
                                    maxLines: 3,
                                    textAlignVertical: TextAlignVertical.top,
                                    decoration: InputDecoration(
                                      hintText: "Eg: All expenses related to restaurant and kitchen supplies",
                                      hintStyle: TextStyle(
                                        color: const Color(0xFF999999),
                                        fontSize:  isTablet ? 8.sp :13.sp,
                                      ),
                                      border: InputBorder.none,
                                      isCollapsed: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 60.h),
                        ],
                      ),
                    ),
                    if (provider.isLoading)
                      Container(
                        color: Colors.black.withOpacity(0.3),
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
                          ),
                        ),
                      ),
                  ],
                ),
                bottomNavigationBar: SafeArea(
                  child: Container(
                    color: Colors.white,
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                    child: SizedBox(
                      width: double.infinity,
                      height:  isTablet ? 28.h :33.h,
                      child: ElevatedButton(
                        onPressed: provider.isLoading ? null : _updateExpenseCategory,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFF75985E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                        ),
                        child: provider.isLoading
                            ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : Text(
                          "Update Category",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.w600,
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

  // Text Field Row
  Widget _buildTextFieldRow({
    required String iconAsset,
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          iconAsset,
          width: isTablet ? 14.w : 22.w,
          height:  isTablet ? 14.h :22.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize:  isTablet ? 8.sp :11.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF999999),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: TextStyle(
                    fontSize:  isTablet ? 8.sp :12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Status Toggle Row
  Widget _buildStatusToggleRow() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          'assets/images/expensecategory.png',
          width: isTablet ? 14.w : 22.w,
          height:  isTablet ? 14.h :22.h,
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
                  fontSize:  isTablet ? 8.sp :13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isActive = true;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 8.w : 12.w,
                          vertical: isTablet ? 4.h : 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: _isActive ? const Color(0xFFEAF7EA) : Colors.transparent,
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: _isActive ? const Color(0xFF27AE60) : const Color(0xFFDDDDDD),
                          ),
                        ),
                        child: Text(
                          "Active",
                          style: TextStyle(
                            fontSize:  isTablet ? 8.sp :11.sp,
                            fontWeight: FontWeight.w500,
                            color: _isActive ? const Color(0xFF27AE60) : const Color(0xFF999999),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isActive = false;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 8.w : 12.w,
                          vertical: isTablet ? 4.h : 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: !_isActive ? const Color(0xFFFDEAEA) : Colors.transparent,
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: !_isActive ? const Color(0xFFEB5757) : const Color(0xFFDDDDDD),
                          ),
                        ),
                        child: Text(
                          "Inactive",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            fontWeight: FontWeight.w500,
                            color: !_isActive ? const Color(0xFFEB5757) : const Color(0xFF999999),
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
    );
  }
}