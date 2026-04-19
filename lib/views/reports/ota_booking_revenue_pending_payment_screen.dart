import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/reports_model/pending_ota_payment_summary_model.dart';
import '../../providers/cashbook/cashbook_list_provider.dart';
import '../../providers/reports/pending_ota_payment_summary_provider.dart';
import '../dashboard/revenue_screen.dart';
import 'ota_booking_payment_page.dart';

class OtaBookingRevenuePendingPaymentScreen extends StatefulWidget {
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? type;
  final bool openAsFilter;

  const OtaBookingRevenuePendingPaymentScreen({
    super.key,
    this.fromDate,
    this.toDate,
    this.type,
    this.openAsFilter = false,
  });

  @override
  State<OtaBookingRevenuePendingPaymentScreen> createState() =>
      _OtaBookingRevenuePendingPaymentScreenState();
}

class _OtaBookingRevenuePendingPaymentScreenState
    extends State<OtaBookingRevenuePendingPaymentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<PendingOtaSourceSummaryProvider>()
          .fetchPendingOtaSourceSummary(
            from: widget.fromDate,
            to: widget.toDate,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          if (widget.openAsFilter) {
            await handleBackAction(context, BackAction.pop);
          } else {
            await handleBackAction(context, BackAction.goToMenu);
          }
        }
      },
      child: Consumer<CashbookProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, _) {
              return Scaffold(
                backgroundColor: const Color(0xFFFFFFFF),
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
                          onTap: () async {
                            if (widget.openAsFilter) {
                              await handleBackAction(context, BackAction.pop);
                            } else {
                              await handleBackAction(
                                context,
                                BackAction.goToMenu,
                              );
                            }
                          },
                          child: Image.asset(
                            'assets/images/white_back_button.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "OTA Payment Management",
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
                body: Stack(children: [otaPendingPaymentsPage()]),
              );
            },
          );
        },
      ),
    );
  }

  Widget sectionHeader({required String title, required bool isCredit}) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final color = isCredit ? const Color(0xff65AE4D) : const Color(0xffD04B4B);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 2.h),
      child: Row(
        children: [
          Container(
            width: isTablet ? 15.w : 26.w,
            height: isTablet ? 15.w : 26.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                isCredit ? Icons.arrow_upward : Icons.arrow_downward,
                color: color,
                size: isTablet ? 10.sp : 16.sp,
              ),
            ),
          ),
          SizedBox(width: isTablet ? 5.sp : 8.w),
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.5.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget otaPendingPaymentsPage() {
    return Consumer<PendingOtaSourceSummaryProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(child: Text(provider.errorMessage!));
        }

        final list = provider.response?.data ?? [];

        if (list.isEmpty) {
          return const Center(child: Text("No pending OTA payments"));
        }

        final debit = list.where((e) {
          final s = e.source.toLowerCase();
          return s.contains("booking");
        }).toList();

        final credit = list.where((e) {
          final s = e.source.toLowerCase();
          return !s.contains("booking");
        }).toList();
        final bool isTablet = ScreenUtil().screenWidth > 600;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Text(
                    "OTA Pending Payments",
                    style: TextStyle(
                      fontSize: isTablet ? 9.5.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (debit.isNotEmpty) ...[
                  sectionHeader(title: "Debit", isCredit: false),
                  ...debit.map((e) => _buildOtaCard(e)),
                ],

                if (credit.isNotEmpty) ...[
                  sectionHeader(title: "Credit", isCredit: true),
                  ...credit.map((e) => _buildOtaCard(e)),
                ],
                SizedBox(height: isTablet ? 10.h : 16.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOtaCard(PendingOtaSourceSummary e) {
    final isCredit = !e.source.toLowerCase().contains("booking");
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return OtaPendingCard(
      name: e.source,
      amount: _formatCurrency(e.totalPendingAmount),
      amountColor: isCredit ? const Color(0xff65AE4D) : const Color(0xffD04B4B),
      logoColor: Colors.white,
      logo: Image.asset(
        _getOtaLogo(e.source),
        width: isTablet ? 32.w : 44.w,
        height: isTablet ? 32.w : 44.w,
        fit: BoxFit.contain,
      ),
      openAsFilter: widget.openAsFilter,
      fromDate: widget.fromDate,
      toDate: widget.toDate,
      type: widget.type,
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return "₹ ${(amount / 100000).toStringAsFixed(2)}L";
    } else if (amount >= 1000) {
      return "₹ ${(amount / 1000).toStringAsFixed(2)}K";
    } else {
      return "₹ ${amount.toStringAsFixed(2)}";
    }
  }

  String _getOtaLogo(String source) {
    final s = source.toLowerCase();

    if (s.contains("agoda")) return "assets/images/ago.png";
    if (s.contains("booking")) return "assets/images/boo.png";
    if (s.contains("expedia")) return "assets/images/exep.png";
    if (s.contains("goibibo")) return "assets/images/go.png";
    if (s.contains("makemytrip")) return "assets/images/mmt.png";

    return "assets/images/default.png";
  }
}

class OtaPendingCard extends StatelessWidget {
  final String name;
  final String amount;
  final Color amountColor;
  final Color logoColor;
  final Widget logo;
  final bool openAsFilter;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? type;

  const OtaPendingCard({
    super.key,
    required this.name,
    required this.amount,
    required this.amountColor,
    required this.logoColor,
    required this.logo,
    required this.openAsFilter,
    this.fromDate,
    this.toDate,
    this.type,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return GestureDetector(
      onTap: () {
        if (openAsFilter) {
          pushFast(
            context,
            RevenueScreen(
              initialStartDate: fromDate,
              initialEndDate: toDate,
              initialType: type,
              initialSource: name,
            ),
            ms: 100,
          );
        } else {
          pushFast(
            context,
            OtaBookingPaymentPage(source: name, totalAmount: amount),
            ms: 100,
          );
        }
      },

      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: 13.w,
          vertical: isTablet ? 5.h : 6.h,
        ),
        padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            logo,

            SizedBox(width: isTablet ? 8.w : 12.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: isTablet ? 8.5.sp : 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Color(0xff000000),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    amount,
                    style: TextStyle(
                      fontSize: isTablet ? 9.5.sp : 15.sp,
                      fontWeight: FontWeight.bold,
                      color: amountColor,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right,
              size: isTablet ? 16.sp : 22.sp,
              color: Color(0xff37474F),
            ),
          ],
        ),
      ),
    );
  }
}
