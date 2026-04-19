import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/expenses/update_expenses_screen.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../models/expense/expense_list_model.dart';
import '../../providers/expense/delete_expense_provider.dart';
import '../../models/expense/expense_adapter.dart';
import '../../providers/expense/expense_list_byid_provider.dart';
import '../../providers/expense/expense_list_provider.dart';
import 'expenses_screen.dart';

class ExpenseDetailsLoaderScreen extends StatefulWidget {
  final int expenseId;

  const ExpenseDetailsLoaderScreen({
    super.key,
    required this.expenseId,
  });

  @override
  State<ExpenseDetailsLoaderScreen> createState() =>
      _ExpenseDetailsLoaderScreenState();
}

class _ExpenseDetailsLoaderScreenState extends State<ExpenseDetailsLoaderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExpense();
    });
  }

  Future<void> _loadExpense() async {
    final provider =
    Provider.of<ExpenseListByIdProvider>(context, listen: false);

    final success = await provider.fetchExpenseById(widget.expenseId);

    if (!mounted) return;

    if (success && provider.expense != null) {
      final expenseForDetails =
      mapExpenseByIdToDetails(provider.expense!);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ExpenseDetailsScreen(
            expense: expenseForDetails,
            canEditAndDelete: true,
          ),
        ),
      );
    } else {
      ToastService.showError(
        context,
        provider.errorMessage ?? "Failed to load expense",
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            const Color(0xFF75985E),
          ),
        ),
      ),
    );
  }
}


class ExpenseDetailsScreen extends StatelessWidget {
  final Expense expense;
  final bool canEditAndDelete;

  const ExpenseDetailsScreen({
    super.key,
    required this.expense,
    required this.canEditAndDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DeleteExpenseProvider(),
      child: _ExpenseDetailsContent(
        expense: expense,
        canEditAndDelete: canEditAndDelete,
      ),
    );
  }
}

class _ExpenseDetailsContent extends StatelessWidget {
  final Expense expense;
  final bool canEditAndDelete;
  const _ExpenseDetailsContent({
    required this.expense,
    required this.canEditAndDelete,
  });

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<DeleteExpenseProvider>(context);

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(120.h),
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFF75985E)),
              padding: EdgeInsets.only(
                top: 45.h,
                left: 12.w,
                right: 12.w,
                bottom: 5.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      height: isTablet ? 20.h : 28.h,
                      width: isTablet ? 20.w : 28.w,
                      child: Image.asset('assets/images/white_back_button.png'),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "Expense Details",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: isTablet ? 20.h : 28.h,
                    width: isTablet ? 20.w : 28.w,
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              // 🧾 BODY
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 12.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Expense Header Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Expense #${expense.expenseCategoryId ?? 'N/A'}",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4CAF50),
                                      ),
                                    ),
                                    if (canEditAndDelete &&
                                        (expense.expenseCategoryName ?? "").toLowerCase() !=
                                            "laundry expense")
                                      Row(
                                        children: [
                                          _assetButton(
                                            asset: 'assets/images/edit.png',
                                            label: 'Edit',
                                            color: const Color(0xFF1976D2),
                                            onTap: () async {
                                              final result = await pushFast(
                                                context,
                                                UpdateExpenseScreen(
                                                  expense: expense,
                                                ),
                                                ms: 100,
                                              );

                                              if (result == true) {
                                                Navigator.of(context).pop(true);
                                                return;
                                              }
                                            },
                                            isTablet: isTablet,
                                          ),
                                          // SizedBox(width: 8.w),
                                          // _assetButton(
                                          //   asset:
                                          //       'assets/images/delete_icon.png',
                                          //   label: 'Delete',
                                          //   color: const Color(0xFFE53935),
                                          //   onTap: () {
                                          //     _showDeletePopup(context);
                                          //   },
                                          //   isTablet: isTablet,
                                          // ),
                                        ],
                                      ),
                                  ],
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  _formatDate(expense.date),
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 10.sp,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF8A8A8A),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 8.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Expense Category",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF63687D),
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  expense.expenseCategoryName ?? "No Category",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF3A3C43),
                                  ),
                                ),
                                if (expense.dueDate != null) ...[
                                  SizedBox(height: 4.h),
                                  Text(
                                    "Due Date: ${_formatDate(expense.dueDate)}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF8A8A8A),
                                    ),
                                  ),
                                ],

                                SizedBox(height: 8.h),
                                CustomPaint(
                                  painter: DottedLinePainter(),
                                  child: Container(
                                    padding: EdgeInsets.only(
                                      top: 8.h,
                                      bottom: 4.h,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Total Amount",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF3A3C43),
                                          ),
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              "₹ ${expense.amount?.toStringAsFixed(2) ?? '0.00'}",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 12.sp,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black,
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Image.asset(
                                              'assets/images/out.png',
                                              width: 15.w,
                                              height: 15.h,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Payment Mode and Status in one row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Payment Mode",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF63687D),
                                            ),
                                          ),
                                          SizedBox(height: 6.h),
                                          Text(
                                            expense.paymentMethod ?? "Not specified",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF3A3C43),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          "Payment Status",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFF63687D),
                                          ),
                                        ),
                                        SizedBox(height: 6.h),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isTablet ? 8.w : 12.w,
                                            vertical: isTablet ? 2.h : 4.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(expense.paymentStatus).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8.r),
                                            border: Border.all(
                                              color: _getStatusColor(expense.paymentStatus),
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            expense.paymentStatus ?? "N/A",
                                            style: TextStyle(
                                              fontSize: isTablet ? 7.sp : 10.sp,
                                              fontWeight: FontWeight.w600,
                                              color: _getStatusColor(expense.paymentStatus),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                SizedBox(height: 12.h),
                                // Payment Details below
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Total Amount",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF63687D),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            "₹ ${expense.amount?.toStringAsFixed(2) ?? '0.00'}",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF3A3C43),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Total Paid",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF63687D),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            "₹ ${expense.totalPaid?.toStringAsFixed(2) ?? '0.00'}",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            "Pending Amount",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: const Color(0xFF63687D),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            "₹ ${expense.pendingAmount?.toStringAsFixed(2) ?? '0.00'}",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Container(
                          //   width: double.infinity,
                          //   padding: EdgeInsets.all(12.w),
                          //   decoration: BoxDecoration(
                          //     color: Colors.white,
                          //     borderRadius: BorderRadius.circular(8.r),
                          //   ),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text(
                          //         "Payment Mode",
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w400,
                          //           color: const Color(0xFF63687D),
                          //         ),
                          //       ),
                          //       SizedBox(height: 6.h),
                          //       Text(
                          //         expense.paymentMethod ?? "Not specified",
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w500,
                          //           color: const Color(0xFF3A3C43),
                          //         ),
                          //       ),
                          //       SizedBox(height: 6.h),
                          //       Text(
                          //         "Total Paid",
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w400,
                          //           color: const Color(0xFF63687D),
                          //         ),
                          //       ),
                          //       SizedBox(height: 6.h),
                          //       Text(
                          //         expense.totalPaid?.toString() ?? "Not specified",
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w500,
                          //           color: const Color(0xFF3A3C43),
                          //         ),
                          //       ),
                          //       SizedBox(height: 6.h),
                          //       Text(
                          //         "Pending Amount",
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w400,
                          //           color: const Color(0xFF63687D),
                          //         ),
                          //       ),
                          //       SizedBox(height: 6.h),
                          //       Text(
                          //         expense.pendingAmount?.toString() ?? "Not specified",
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w500,
                          //           color: const Color(0xFF3A3C43),
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          SizedBox(height: 8.h),
                          if (expense.notes != null &&
                              expense.notes!.isNotEmpty)
                            Column(
                              children: [
                                _infoCard(
                                  "Description",
                                  expense.notes!,
                                  isTablet,
                                ),
                                SizedBox(height: 8.h),
                              ],
                            ),

                          SizedBox(height: 8.h),
                          if (expense.documents != null &&
                              expense.documents!.isNotEmpty)
                            Column(
                              children: expense.documents!.map((doc) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: 8.h),
                                  child: _documentTile(
                                    context: context,
                                    fileUrl: BaseUrl.imageUrl + doc.document,
                                    isTablet: isTablet,
                                  ),
                                );
                              }).toList(),
                            ),

                          if (expense.notes == null &&
                              expense.documents == null)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                "No additional information available",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF8A8A8A),
                                  fontStyle: FontStyle.italic,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (expenseProvider.isDeleting)
                      Container(
                        color: Colors.black.withOpacity(0.3),
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              const Color(0xFF6E8C59),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _documentTile({
    required BuildContext context,
    required String fileUrl,
    required bool isTablet,
  }) {
    final fileName = fileUrl.split('/').last;
    return GestureDetector(
      onTap: () => _openDocument(context, fileUrl, isTablet),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
              decoration: BoxDecoration(
                color: const Color(0xffF9F9F9),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xffE9E9E9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/file.png',
                        width: isTablet ? 20.w : 24.w,
                        height: isTablet ? 20.h : 24.h,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          fileName,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Padding(
                    padding: EdgeInsets.only(left: 36.w),
                    child: Text(
                      "Click to view",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xffE85829),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDocument(BuildContext context, String url, bool isTablet) {
    final lower = url.toLowerCase();

    if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.pdf') ||
        lower.endsWith('.jpeg')) {
      _viewNetworkImage(context, url, isTablet);
    } else {}
  }

  void _viewNetworkImage(BuildContext context, String imageUrl, bool isTablet) {
    final fileName = imageUrl.split('/').last;
    final isPdf = imageUrl.toLowerCase().endsWith('.pdf');
    if(isPdf){
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PdfViewerScreen(
            title: fileName,
            isTablet: isTablet, pdfUrl: imageUrl,
          ),
        ),
      );
    }
    //
    else{
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenImageViewer(
          imageUrl: imageUrl,
          title: fileName,
          isTablet: isTablet,
        ),
      ),
    );}
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Date not available";

    try {
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return date.toIso8601String();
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

  Widget _assetButton({
    required String asset,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool isTablet,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: isTablet ? 3.h : 6.h,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(isTablet ? 3.r : 5.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              asset,
              width: isTablet ? 10.w : 12.w,
              height: isTablet ? 10.h : 12.h,
              color: color,
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, String value, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF63687D),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF3A3C43),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeletePopup(BuildContext context) {
    final expenseProvider = Provider.of<DeleteExpenseProvider>(
      context,
      listen: false,
    );
    final isTablet = MediaQuery.of(context).size.width > 600;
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
              // White rounded popup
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
                      "Delete Transaction",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Are you sure you want to delete this transaction? Deleted transaction cannot be retrieved",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF5B6375),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // ❌ No Keep
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              height: 38.h,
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
                                    fontSize: isTablet ? 8.sp : 12.sp,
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
                              _deleteExpense(context, expenseProvider);
                            },
                            child: Container(
                              height: 38.h,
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
                                    fontSize: isTablet ? 8.sp : 12.sp,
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
              Positioned(
                top: -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40.w,
                    height: 40.h,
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

  void _deleteExpense(
    BuildContext context,
    DeleteExpenseProvider expenseProvider,
  ) async {
    final expenseId = expense.expenseId?.toString() ?? '';
    if (expenseId.isEmpty) {
      ToastService.showError(context, "Invalid expense ID");

      return;
    }

    final success = await expenseProvider.deleteExpense(expenseId);

    if (success) {
      ToastService.showSuccess(context, "Expense deleted successfully");

      final expenseListProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );
      await expenseListProvider.fetchExpenses();

      // Navigate back with a result to indicate success
      Navigator.pop(context, true);

      pushReplacementFast(context, ExpensesScreen(), ms: 100);
    } else {
      ToastService.showError(context, "Failed to delete expense");
    }
  }
}

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9D9D9)
      ..strokeWidth = 1;
    const dashWidth = 4;
    const dashSpace = 4;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String title;
  final bool isTablet;

  const PdfViewerScreen({
    super.key,
    required this.pdfUrl,
    required this.title,
    required this.isTablet,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool _isLoading = true;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }

  Future<void> _downloadPdf() async {
    try {
      final response = await http.get(Uri.parse(widget.pdfUrl));
      final bytes = response.bodyBytes;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_receipt.pdf');
      await file.writeAsBytes(bytes);
      setState(() {
        localPath = file.path;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading PDF: $e");
      if (mounted) {
        ToastService.showError(context, "Could not load PDF");
        Navigator.pop(context);
      }
    }
  }

  Future<int?> _getSdkInt() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    }
    return null;
  }

  Future<void> _downloadPdfFile() async {
    setState(() => _isDownloading = true);

    try {
      final response = await http.get(Uri.parse(widget.pdfUrl));

      if (response.statusCode != 200) {
        throw Exception("Failed to fetch PDF: ${response.statusCode}");
      }

      final Uint8List bytes = response.bodyBytes;

      String fileName = _getCleanPdfFileName(widget.pdfUrl);

      if (!fileName.toLowerCase().endsWith('.pdf')) {
        fileName = '$fileName.pdf';
      }

      debugPrint('Downloading PDF with filename: $fileName');

      const docsChannel = MethodChannel('app.channel.documents');

      if (Platform.isAndroid) {
        final sdkInt = await _getSdkInt() ?? 0;

        if (sdkInt < 29) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            if (!mounted) return;
            ToastService.showError(context, 'Storage permission denied');
            return;
          }
        }

        final result = await docsChannel.invokeMethod('saveFileToDownloads', {
          'fileName': fileName,
          'bytes': bytes,
          'mimeType': 'application/pdf',
        });

        if (!mounted) return;
        if (result is String && result.isNotEmpty) {
          ToastService.showSuccess(context, 'PDF saved to Downloads');
        } else {
          ToastService.showError(context, 'Failed to save PDF');
        }
      } else if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);

        if (!mounted) return;
        ToastService.showSuccess(context, "PDF saved to app documents");


      }
    } catch (e) {
      debugPrint('PDF download error: $e');
      if (!mounted) return;
      ToastService.showError(context, "Download failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  String _getCleanPdfFileName(String url) {
    String fileName = url.split('/').last.split('?').first;

    fileName = fileName.replaceAll(RegExp(r'[^\w\s.-]'), '_');

    if (!fileName.toLowerCase().endsWith('.pdf')) {
      if (fileName.contains('.')) {
        fileName = fileName.substring(0, fileName.lastIndexOf('.'));
      }
      fileName = '$fileName.pdf';
    }

    return fileName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(widget.isTablet ? 50.h : kToolbarHeight),
        child: AppBar(
          backgroundColor: const Color(0xFF75985E),
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: widget.isTablet ? 8.h : 0,
              ),
              child: Row(
                children: [
                  // Back Button
                  SizedBox(
                    width: widget.isTablet ? 30.w : 40.w,
                    child: Padding(
                      padding: EdgeInsets.only(left: widget.isTablet ? 8.w : 12.w),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          fit: BoxFit.contain,
                          height: widget.isTablet ? 18.h : 24.h,
                        ),
                      ),
                    ),
                  ),
                  // Title
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Download Button
                  Padding(
                    padding: EdgeInsets.only(right: widget.isTablet ? 8.w : 12.w),
                    child: _isDownloading
                        ? SizedBox(
                      width: widget.isTablet ? 16.w : 20.w,
                      height: widget.isTablet ? 16.w : 20.w,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : ElevatedButton.icon(
                      onPressed: _downloadPdfFile, // Changed to PDF download
                      icon: Icon(
                        Icons.download,
                        color: Colors.white,
                        size: widget.isTablet ? 10.sp : 16.sp,
                      ),
                      label: Text(
                        "Download",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: widget.isTablet ? 7.sp : 11.sp,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF75985E),
                        elevation: 0,
                        side: const BorderSide(color: Colors.white, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.isTablet ? 6.w : 8.w,
                          vertical: widget.isTablet ? 4.h : 4.h,
                        ),
                        minimumSize: Size(0, widget.isTablet ? 24.h : 28.h),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF75985E)))
          : PDFView(
        filePath: localPath,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: false,
        pageFling: false,
        backgroundColor: Colors.grey,
      ),
    );
  }
}

class FullScreenImageViewer extends StatefulWidget {
  final String imageUrl;
  final String title;
  final bool isTablet;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.isTablet,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  bool _isDownloading = false;

  Future<int?> _getSdkInt() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    }
    return null;
  }

  Future<void> _downloadImage() async {
    setState(() => _isDownloading = true);

    try {
      final response = await http.get(Uri.parse(widget.imageUrl));

      if (response.statusCode != 200) {
        throw Exception("Failed to fetch image: ${response.statusCode}");
      }

      final Uint8List bytes = response.bodyBytes;

      String fileName = _getCleanImageFileName(widget.imageUrl);

      debugPrint('Downloading image with filename: $fileName');

      const docsChannel = MethodChannel('app.channel.documents');

      if (Platform.isAndroid) {
        final sdkInt = await _getSdkInt() ?? 0;

        if (sdkInt < 29) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            if (!mounted) return;
            ToastService.showError(context, 'Storage permission denied');
            return;
          }
        }

        final result = await docsChannel.invokeMethod('saveImageToDownloads', {
          'fileName': fileName,
          'bytes': bytes,
        });

        if (!mounted) return;
        if (result is String && result.isNotEmpty) {
          ToastService.showSuccess(context, 'Image saved to Downloads');
        } else {
          ToastService.showError(context, 'Failed to save image');
        }
      } else if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);

        if (!mounted) return;
        ToastService.showSuccess(context, "Image saved to app documents");
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (!mounted) return;
      ToastService.showError(context, "Download failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  String _getCleanImageFileName(String url) {
    String fileName = url.split('/').last.split('?').first;

    if (fileName.toLowerCase().endsWith('.pdf')) {
      fileName = fileName.substring(0, fileName.length - 4);
    }

    final lowerName = fileName.toLowerCase();
    if (!lowerName.endsWith('.jpg') &&
        !lowerName.endsWith('.jpeg') &&
        !lowerName.endsWith('.png') &&
        !lowerName.endsWith('.webp')) {
      if (fileName.contains('.')) {
        fileName = fileName.substring(0, fileName.lastIndexOf('.'));
      }
      fileName = '$fileName.jpg';
    }

    return fileName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(widget.isTablet ? 50.h : kToolbarHeight),
        child: AppBar(
          backgroundColor: const Color(0xFF75985E),
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: widget.isTablet ? 8.h : 0,
              ),
              child: Row(
                children: [
                  // Back Button
                  SizedBox(
                    width: widget.isTablet ? 30.w : 40.w,
                    child: Padding(
                      padding: EdgeInsets.only(left: widget.isTablet ? 8.w : 12.w),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          fit: BoxFit.contain,
                          height: widget.isTablet ? 18.h : 24.h,
                        ),
                      ),
                    ),
                  ),
                  // Title
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Download Button
                  Padding(
                    padding: EdgeInsets.only(right: widget.isTablet ? 8.w : 12.w),
                    child: _isDownloading
                        ? SizedBox(
                            width: widget.isTablet ? 16.w : 20.w,
                            height: widget.isTablet ? 16.w : 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: _downloadImage,
                            icon: Icon(
                              Icons.download,
                              color: Colors.white,
                              size: widget.isTablet ? 10.sp : 16.sp,
                            ),
                            label: Text(
                              "Download",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: widget.isTablet ? 7.sp : 11.sp,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              elevation: 0,
                              side: const BorderSide(color: Colors.white, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: widget.isTablet ? 6.w : 8.w,
                                vertical: widget.isTablet ? 4.h : 4.h,
                              ),
                              minimumSize: Size(0, widget.isTablet ? 24.h : 28.h),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          clipBehavior: Clip.none,
          minScale: 0.5,
          maxScale: 5.0,
          child: Image.network(
            widget.imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Text(
                'Unable to load image',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _getStatusColor(String? status) {
  if (status == null) return Colors.grey;

  // Trim and check the actual values from your API
  final trimmedStatus = status.trim().toLowerCase();

  if (trimmedStatus == 'paid') {
    return Colors.green;
  } else if (trimmedStatus == 'not paid') {
    return Colors.red;
  } else if (trimmedStatus == 'partially paid') {
    return Colors.orange;
  } else {
    return Colors.grey;
  }
}