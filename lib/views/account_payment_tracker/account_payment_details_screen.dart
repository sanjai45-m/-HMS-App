import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/account_payment_tracker/account_payment_tracker_model.dart';
import '../../providers/account_payment_tracker/account_payment_tracker_provider.dart';
import 'account_payment_tracker_screen.dart';
import 'edit_payment_tracker_screen.dart';

class AccountPaymentDetailsScreen extends StatefulWidget {
  final AccountSummaryModel summary;
  final int accountId;

  const AccountPaymentDetailsScreen({
    super.key,
    required this.summary,
    required this.accountId,
  });

  @override
  State<AccountPaymentDetailsScreen> createState() =>
      _AccountPaymentDetailsScreenState();
}

class _AccountPaymentDetailsScreenState
    extends State<AccountPaymentDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool get isTablet => ScreenUtil().screenWidth > 600;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AccountPaymentTrackerProvider>(
        context,
        listen: false,
      );

      provider.clearData();

      provider.updateAccountId(widget.accountId);

      provider.updateStatusFilter("All Status");

      provider.fetchAccountPayments();
    });
  }

  void _scrollListener() {
    final provider = context.read<AccountPaymentTrackerProvider>();

    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      if (!provider.isLoading && provider.hasMore) {
        provider.fetchAccountPayments(loadMore: true);
      }
    }
  }

  Widget _buildErrorWidget(String errorMessage) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 50.w, color: Colors.red),
            SizedBox(height: 16.h),
            Text(
              'Error',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        pushReplacementFast(context, AccountPaymentTrackerScreen());
      },
      child: Consumer<AccountPaymentTrackerProvider>(
        builder: (context, provider, child) {
          final payments = provider.payments;
          final summary = widget.summary;

          return ResponsiveBuilder(
            builder: (context, _) {
              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF75985E), Color(0xFF75985E)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    padding: isTablet
                        ? EdgeInsets.only(
                            top: 45.h,
                            left: 12.w,
                            right: 12.w,
                            bottom: 5.h,
                          )
                        : EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top + 10.h,
                            left: 16.w,
                            right: 16.w,
                            bottom: 10.h,
                          ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            pushReplacementFast(
                              context,
                              AccountPaymentTrackerScreen(),
                            );
                          },
                          child: Image.asset(
                            'assets/images/white_back_button.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "Account Payment Details",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 14.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: isTablet ? 20.w : 26.w),
                      ],
                    ),
                  ),
                ),
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 20.w, top: 10.h),
                      child: Text(
                        "Account Summary",
                        style: TextStyle(
                          fontSize: isTablet ? 10.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.all(isTablet ? 10.w : 15.w),
                      padding: EdgeInsets.all(isTablet ? 10.w : 20.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  summary.bankName,
                                  style: TextStyle(
                                    fontSize: isTablet ? 10.sp : 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      final provider =
                                          Provider.of<
                                            AccountPaymentTrackerProvider
                                          >(context, listen: false);

                                      if (provider.payments.isNotEmpty) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                EditPaymentTrackerScreen(
                                                  payment:
                                                      provider.payments.first,
                                                  onUpdateSuccess: () {
                                                    provider.fetchAccountPayments();
                                                  },
                                                ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'No payments available to edit',
                                            ),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: width * 0.025,
                                        vertical: height * 0.006,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECF0FF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            "assets/images/edit_purple.png",
                                            height: isTablet ? 12.h : 15.h,
                                            width: isTablet ? 12.w : 15.w,
                                          ),
                                          SizedBox(width: width * 0.01),
                                          Text(
                                            "Edit",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: Color(0xFF475CB2),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: width * 0.03),
                                  // GestureDetector(
                                  //   onTap: () {
                                  //     _showDeleteAmenityBottomSheet(context);
                                  //   },
                                  //   child: Container(
                                  //     padding: EdgeInsets.symmetric(
                                  //       vertical: height * 0.006,
                                  //       horizontal: width * 0.01,
                                  //     ),
                                  //     decoration: BoxDecoration(
                                  //       color: Color(0xFFFEF3F4),
                                  //       borderRadius: BorderRadius.circular(5.r),
                                  //     ),
                                  //     child: Image.asset(
                                  //       'assets/images/delete_icon.png',
                                  //       height: isTablet ? 13.h : 15.h,
                                  //       width: isTablet ? 12.w : 15.w,
                                  //       color: const Color(0xffD11A2A),
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 5.h),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffE7F6FF),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              summary.bankAccountNo,
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xff3377FF),
                              ),
                            ),
                          ),
                          SizedBox(height: isTablet ? 6.h : 10.h),

                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  title: "Total Credit",
                                  value:
                                      "₹ ${summary.totalCredit.toStringAsFixed(2)}",
                                  color: Colors.green,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _buildStatCard(
                                  title: "Total Debit",
                                  value:
                                      "₹ ${summary.totalDebit.toStringAsFixed(2)}",
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isTablet ? 6.h : 10.h),

                          Container(
                            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: const Color(0xFFE9ECEF),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Net Balance:",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xff2F2F2F),
                                  ),
                                ),
                                Text(
                                  "₹ ${(summary.totalCredit - summary.totalDebit).toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 9.sp : 16.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xff2F2F2F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      color: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 15.w,
                        vertical: 12.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Payment History",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF444444),
                            ),
                          ),
                          Text(
                            "Total: ${payments.length} records",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 12.sp,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: provider.isLoading && payments.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : provider.errorMessage != null && payments.isEmpty
                          ? _buildErrorWidget(provider.errorMessage!)
                          : payments.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/no_feedback.png',
                                    width: 150.w,
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    "No payment records found",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Stack(
                              children: [
                                ListView.builder(
                                  controller: _scrollController,
                                  padding: EdgeInsets.fromLTRB(
                                    15.w,
                                    10.h,
                                    15.w,
                                    90.h,
                                  ),
                                  itemCount: payments.length,
                                  itemBuilder: (context, index) {
                                    final payment = payments[index];
                                    return _buildPaymentCard(
                                      context,
                                      payment,
                                      isLast: index == payments.length - 1,
                                    );
                                  },
                                ),
                                if (provider.isLoading && payments.isNotEmpty)
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      height: 60.h,
                                      color: Colors.white.withOpacity(0.8),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                const Color(0xFF75985E),
                                              ),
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
        },
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xff64748B),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 9.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(
    BuildContext context,
    AccountPaymentTrackModel payment, {
    bool isLast = false,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 6.h),
      padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.paymentPurpose.isNotEmpty
                          ? payment.paymentPurpose
                          : "${payment.paymentType} Transaction",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: payment.paymentType == "Credit"
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: payment.paymentType == "Credit"
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      payment.paymentType == "Credit"
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      size: isTablet ? 10.sp : 14.sp,
                      color: payment.paymentType == "Credit"
                          ? Colors.green
                          : Colors.red,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      payment.paymentType,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                        color: payment.paymentType == "Credit"
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "From",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xff64748B),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      payment.from,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "To",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 11.sp,
                        color: const Color(0xff64748B),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      payment.to,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),
          Divider(height: 1.h, color: Colors.grey.shade300),
          SizedBox(height: 10.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Date",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xff64748B),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    _formatDate(payment.paymentDate),
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Amount",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xff64748B),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "₹ ${payment.amount.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: isTablet ? 9.sp : 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xff2F2F2F),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Status",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xff64748B),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: payment.status
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      payment.status ? "Active" : "Inactive",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        fontWeight: FontWeight.w600,
                        color: payment.status ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }
}
