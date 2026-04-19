import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget listSecondLine(String username, String contact, String price) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    height: isTablet ? 60.h : 82.h,
    width: isTablet ? 340.w : 352.w,
    margin: EdgeInsets.fromLTRB(10.w, 0.h, 10.w, isTablet ? 8.h : 0.h),
    child: Stack(
      children: [
        // Left Block (Contact)
        Positioned(
          left: 10.w,
          top: 0,
          child: subSecondLinePositioned(username == ""?'N/A':username, 'Contact'),
        ),

        Positioned(
          left: 176.w,
          top: 0,
          child: subSecondLinePositioned(contact=='0'?'N/A':contact.toString(), 'Phone'),
        ),
        Positioned(
          bottom: 0,
          left: 10.w,
          top: isTablet ? 28.h : 38.h,
          child: subSecondLinePositioned(
            price,
            'Pending amount',
            color: Color(0xFFBF7D1A),
          ),
        ),
      ],
    ),
  );
}

Widget subSecondLinePositioned(String value, String title, {Color? color}) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return SizedBox(
    height: isTablet ? 26.h : 36.h,
    width: isTablet ? 170.w : 166.w,
    child: Stack(
      children: [
        // Title
        Positioned(
          left: 0,
          top: 0,
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: Color(0xFF7D8490),
            ),
          ),
        ),

        Positioned(
          left: 0,
          top: isTablet ? 14.h : 18.h,
          child: Text(
            value,

            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: color != null ? color : Color(0xFF000000),
            ),
          ),
        ),
      ],
    ),
  );
}
