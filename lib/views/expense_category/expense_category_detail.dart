import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/expense_category/expense_category_model.dart';
import '../../providers/expense_category/delete_expense_category_provider.dart';
import '../../providers/expense_category/expense_category_provider.dart'; // Add your existing provider
import '../../providers/expense_category/update_expense_provider.dart';
import 'Update_Expense_Category.dart';
import 'expense_category_screen.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class ExpenseCategoryDetailScreen extends StatelessWidget {
  final ExpenseCategory category;

  final bool canEditAndDelete;
  const ExpenseCategoryDetailScreen({super.key, required this.category,required this.canEditAndDelete,});

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        final bool isActive = category.status;
        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(
            title: "Expense Category Details",
            onBack: () => Navigator.pop(context),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.expenseCategoryName,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  category.description,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    color: const Color(0xFF6B6E7B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (canEditAndDelete)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ChangeNotifierProvider(
                                            create: (context) =>
                                                UpdateExpenseCategoryProvider(),
                                            child: UpdateExpenseCategoryScreen(
                                              category: category,
                                            ),
                                          ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width:  isTablet ? 50.w :60.w,
                                  height:  isTablet ? 22.h :24.h,
                                  padding: EdgeInsets.only(
                                    top: 5.h,
                                    right: 7.w,
                                    bottom: 5.h,
                                    left: 7.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECF0FF),
                                    borderRadius: BorderRadius.circular(5.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        'assets/images/puredit.png',
                                        width:  isTablet ? 10.w :15.w,
                                        height: isTablet ? 10.h : 14.h,
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(
                                        "Edit",
                                        style: TextStyle(
                                          color: const Color(0xFF5B7FDB),
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // SizedBox(width: 8.w),
                              // GestureDetector(
                              //   onTap: () {
                              //     _showDeletePopup(context);
                              //   },
                              //   child: Container(
                              //     width:  isTablet ? 60.w :80.w,
                              //     height: 24.h,
                              //     padding: EdgeInsets.only(
                              //       top: 5.h,
                              //       right: 7.w,
                              //       bottom: 5.h,
                              //       left: 7.w,
                              //     ),
                              //     decoration: BoxDecoration(
                              //       color: const Color(0xFFFEF3F4),
                              //       borderRadius: BorderRadius.circular(5.r),
                              //     ),
                              //     child: Row(
                              //       mainAxisSize: MainAxisSize.min,
                              //       children: [
                              //         Image.asset(
                              //           'assets/images/delete_icon.png',
                              //           width:  isTablet ? 10.w :22.w,
                              //           height:  isTablet ? 10.h :22.h,
                              //         ),
                              //         SizedBox(width: 5.w),
                              //         Text(
                              //           "Delete",
                              //           style: TextStyle(
                              //             color: const Color(0xFFEB5569),
                              //             fontSize: isTablet ? 8.sp : 12.sp,
                              //             fontWeight: FontWeight.w500,
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      // Thin line separator
                      Container(height: 1.h, color: const Color(0xFFEDEDED)),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Status",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF4B5563),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? const Color(0xFFEAF7EA)
                                        : const Color(0xFFFDEAEA),
                                    borderRadius: BorderRadius.circular(6.r),
                                    border: Border.all(
                                      color: isActive
                                          ? const Color(0xFFD7F2CD)
                                          : const Color(0xFFF2CDCD),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    isActive ? "Active" : "Inactive",
                                    style: TextStyle(
                                      color: isActive
                                          ? const Color(0xFF27AE60)
                                          : const Color(0xFFEB5757),
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Created Date",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF4B5563),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  _formatDate(category.createdDate),
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 20.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Last Updated On",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: const Color(0xFF4B5563),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                category.updatedDate != null
                                    ? _formatDate(category.updatedDate!)
                                    : _formatDate(category.createdDate),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeletePopup(BuildContext context) {
    final deleteProvider = Provider.of<DeleteExpenseCategoryProvider>(
      context,
      listen: false,
    );
    bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(13.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Delete Expense Category",
                      style: TextStyle(
                        fontSize:  isTablet ? 8.sp :14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Are you sure you want to delete this expense category? Deleted category cannot be retrieved",
                      style: TextStyle(
                        fontSize:  isTablet ? 8.sp :12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF5B6375),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: isTablet ? 22.h : 38.h,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4E4E4),
                                border: Border.all(
                                  color: const Color(0xFFE4E4E4),
                                ),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Text(
                                  "No, Keep",
                                  style: TextStyle(
                                    fontSize:  isTablet ? 8.sp :12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _deleteExpenseCategory(context, deleteProvider);
                            },
                            child: Container(
                              height: isTablet ? 22.h : 38.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF75985E),
                                border: Border.all(
                                  color: const Color(0xFF75985E),
                                ),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Text(
                                  "Yes, Delete",
                                  style: TextStyle(
                                    fontSize:  isTablet ? 8.sp :12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ⭕ Floating X button
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width:  isTablet ? 30.w :40.w,
                    height: isTablet ? 30.h : 40.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3A3C43),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  void _deleteExpenseCategory(
    BuildContext context,
    DeleteExpenseCategoryProvider deleteProvider,
  ) async {
    final categoryId = category.expenseCategoryId?.toString() ?? '';

    if (categoryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid category ID'),
          backgroundColor: Color(0xFFE53935),
        ),
      );
      return;
    }

    final success = await deleteProvider.deleteExpenseCategory(categoryId);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleteProvider.successMessage ??
                'Expense category deleted successfully',
          ),
          backgroundColor: const Color(0xFF4CAF50),
        ),
      );

      final expenseCategoryProvider = Provider.of<ExpenseCategoryProvider>(
        context,
        listen: false,
      );
      await expenseCategoryProvider.fetchExpenseCategories(context: context);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const ExpenseCategoryScreen()),
        (Route<dynamic> route) => route.isFirst,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleteProvider.errorMessage ?? 'Failed to delete expense category',
          ),
          backgroundColor: const Color(0xFFE53935),
        ),
      );
      Navigator.pop(context);
    }
  }
}
