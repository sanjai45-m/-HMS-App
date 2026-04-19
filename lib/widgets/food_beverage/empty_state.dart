import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget emptyStateWidget(String message) {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  return Padding(
    padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
    child: Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/empty_foodbeverage.png',
            width: isTablet ? 180.w : 230.w,
            height: isTablet ? 170.h : 190.h,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 5.h),
          SizedBox(
            width: isTablet ? 280.w : 320.w,
            child: Column(
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    height: 1.5,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  'No food or beverage items yet. Add items to start building your menu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isTablet ? 6.sp : 10.sp,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    height: 1.4,
                    color: const Color(0xff606A77),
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
