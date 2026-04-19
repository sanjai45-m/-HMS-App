import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../models/dashboard/restaurant_dashboard_model.dart';

class FoodOrderBreakdownCard extends StatelessWidget {
  final bool isTablet;
  final OrderBillingBreakdown? breakdown;

  const FoodOrderBreakdownCard({
    super.key,
    required this.isTablet,
    this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final cashAmount = breakdown?.cashAmount ?? 0.0;
    final postToBillAmount = breakdown?.postToBillAmount ?? 0.0;

    // Use percentages exactly from model (rounded for display)
    int cashPctInt = (breakdown?.cashPercentage ?? 0).round();
    int postPctInt = (breakdown?.postToBillPercentage ?? 0).round();

    // clamp to 0..100
    cashPctInt = cashPctInt.clamp(0, 100);
    postPctInt = postPctInt.clamp(0, 100);

    final bool bothZero = cashPctInt == 0 && postPctInt == 0;

    final Color cashColor = const Color(0xFF75985E);
    final Color postColor = const Color(0xFFFF8A58);

    String _fmt(double v) {
      if (v == v.roundToDouble()) return '₹${v.toInt()}';
      return '₹${v.toStringAsFixed(2)}';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            offset: Offset(0, 4),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Food Order Breakdown',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1C1C1C),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _OrderItemDot(
                'Paid by Cash',
                _fmt(cashAmount),
                cashColor,
                isTablet,
              ),
              _OrderItemDot(
                'Post to Bill',
                _fmt(postToBillAmount),
                postColor,
                isTablet,
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // Percentage bar area
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xffEEEEEE), width: 1.3),
              color: Colors.white,
            ),
            child: SizedBox(
              height: isTablet ? 16.h : 24.h,
              child: bothZero
              // BOTH ZERO -> transparent bar with centered "No Data"
                  ? Center(
                child: Text(
                  'No Data',
                  style: TextStyle(
                    color: const Color(0xFF8B8B8B),
                    fontSize: isTablet ? 6.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
              // Otherwise draw segments using provided percentages
                  : Row(
                children: [
                  // CASH segment (render only if percentage > 0)
                  if (cashPctInt > 0)
                    Expanded(
                      flex: cashPctInt,
                      child: Container(
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: cashColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8.r),
                            bottomLeft: Radius.circular(8.r),
                            topRight: postPctInt == 0 ? Radius.circular(8.r) : Radius.zero,
                            bottomRight: postPctInt == 0 ? Radius.circular(8.r) : Radius.zero,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${cashPctInt.toString()}%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),

                  // small gap only when both segments present
                  if (cashPctInt > 0 && postPctInt > 0) SizedBox(width: 2.w),

                  // POST TO BILL segment (render only if percentage > 0)
                  if (postPctInt > 0)
                    Expanded(
                      flex: postPctInt,
                      child: Container(
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: postColor,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(8.r),
                            bottomRight: Radius.circular(8.r),
                            topLeft: cashPctInt == 0 ? Radius.circular(8.r) : Radius.zero,
                            bottomLeft: cashPctInt == 0 ? Radius.circular(8.r) : Radius.zero,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${postPctInt.toString()}%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),

          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  Widget _OrderItemDot(String title, String amount, Color color, bool isTablet) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 4.r, backgroundColor: color),
                SizedBox(width: 6.w),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1C1C1C),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(top: 4.h, left: 14.w),
              child: Text(
                amount,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1C1C1C),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}


