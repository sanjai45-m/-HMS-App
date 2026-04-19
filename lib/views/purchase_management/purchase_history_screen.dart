import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/purchase/purchase_list_response.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class PurchaseHistory extends StatefulWidget {
  final PurchaseItem purchaseItem;

  const PurchaseHistory({super.key, required this.purchaseItem});

  @override
  State<PurchaseHistory> createState() => _PurchaseHistoryState();
}

class _PurchaseHistoryState extends State<PurchaseHistory> {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final purchase = widget.purchaseItem;

    final List<Map<String, String>> timeline = [
      // {
      //   'dateTime': _formatDate(purchase.purchaseDate),
      //   'description': 'Bill Created for ₹ ${purchase.totalCost.toStringAsFixed(2)}',
      // },
      ...purchase.payments.map(
        (p) => {
          'dateTime': _formatDate(p.paymentDate),
          'description':
              'Payment Received ₹ ${p.paidAmount} via ${p.paymentType}',
        },
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xfff9f9f9),
      appBar: GradientAppBar(
        title: "Purchase History",
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(top: height * 0.015),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.w),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < timeline.length; i++) ...[
                  _buildTimelineItem(
                    context,
                    dateTime: timeline[i]['dateTime']!,
                    description: timeline[i]['description']!,
                    isTablet: isTablet,
                  ),
                  if (i != timeline.length - 1) _dashedDivider(width),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return "-";
    try {
      final date = DateTime.parse(rawDate);
      return "${date.day} ${_monthName(date.month)} ${date.year}, ${_formatTime(date)}";
    } catch (_) {
      return rawDate;
    }
  }

  String _monthName(int month) {
    const months = [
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
    return months[month - 1];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final amPm = date.hour >= 12 ? "PM" : "AM";
    final minute = date.minute.toString().padLeft(2, '0');
    return "$hour:$minute $amPm";
  }

  Widget _buildTimelineItem(
    BuildContext context, {
    required String dateTime,
    required String description,
    required bool isTablet,
  }) {
    final width = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isTablet ? width * 0.01 : width * 0.02),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: width * 0.015),
            width: width * 0.035,
            height: width * 0.035,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF25A249), width: 1.5),
            ),
            alignment: Alignment.center,
            child: Container(
              width: width * 0.018,
              height: width * 0.018,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF25A249),
              ),
            ),
          ),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateTime,
                  style: TextStyle(
                    color: const Color(0xFF6C757D),
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: isTablet ? width * 0.005 : width * 0.01),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashedDivider(double width) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: width * 0.02),
      width: double.infinity,
      height: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boxWidth = constraints.constrainWidth();
          const dashWidth = 5.0;
          const dashSpace = 4.0;
          final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(dashCount, (_) {
              return SizedBox(
                width: dashWidth,
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.grey.shade400),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
