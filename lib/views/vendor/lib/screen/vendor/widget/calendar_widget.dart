import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget calendarwidget(String date) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    height: isTablet ? 12.h :18.h,
    width: 402.w,
    child: Row(
      children: [
        SizedBox(
            height: 18.h,
            width: 18.w,
            child: Image(image: AssetImage('assets/images/calendar.png'))),
        SizedBox(width: 5.w),
        Container(
          height: 16.h,
          width: 120.w,
          child: Text(
            '${date}',
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Color(0xFF6B6E7B),
            ),
          ),
        ),
      ],
    ),
  );
}
