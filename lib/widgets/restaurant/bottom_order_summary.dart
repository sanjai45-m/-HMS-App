import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../providers/cart/cart_provider.dart';

class BottomOrderSummary extends StatefulWidget {
  final VoidCallback onViewSummaryPressed;

  const BottomOrderSummary({super.key, required this.onViewSummaryPressed});

  @override
  State<BottomOrderSummary> createState() => _BottomOrderSummaryState();
}

class _BottomOrderSummaryState extends State<BottomOrderSummary> {
  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;

    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        if (cartProvider.totalItems == 0) return const SizedBox.shrink();

        return SizedBox(
          height: isTablet ? 55.h : 65.h,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 12.w : 20.w,
              vertical: isTablet ? 6.h : 10.h,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6.r,
                  offset: Offset(0, -2.h),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Orders',
                      style: TextStyle(
                        // Tablet font reduced
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF666666),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      '${cartProvider.totalItems} Item${cartProvider.totalItems > 1 ? 's' : ''} Added',
                      style: TextStyle(
                        // Tablet font reduced
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),

                SizedBox(
                  height: isTablet ? 28.h : 36.h,
                  child: ElevatedButton(
                    onPressed: widget.onViewSummaryPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF75985E), // green
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      // Reduced padding for tablet
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 12.w : 18.w,
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'View Bill Summary',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
