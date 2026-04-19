import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart';

Widget listfirstline(String companyname, bool Status) {
  bool isTablet = ScreenUtil().screenWidth > 600;
  return Container(
    height: isTablet ? 22.h : 46.h,
    width: isTablet ? 340.w : 352.w,
    margin: EdgeInsets.fromLTRB(10.w, isTablet ? 8.h : 12.h, 10.w, isTablet ? 6.h : 10.h),
    child: Stack(
      children: [
        Positioned(
          left: 10.w,
          top: 0,
          bottom: 0,
          child: Container(
            height: isTablet ? 22.h : 46.h,
            width: isTablet ? 22.h : 46.h,
            decoration: BoxDecoration(
              color: Color(0x1A137FEC),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                'assets/images/Icon.png',
                height: isTablet ? 10.h : 22.h,
                width: isTablet ? 10.h : 22.h,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),



        // Company Name text
        Positioned(
          left: 10.w + (isTablet ? 22.h : 46.h) + (isTablet ? 12.w : 20.w),
          top: isTablet ? 2.h : 12.h,
          right: 90.w,
          child: Text(
            companyname,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Color(0xFF111418),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        // Status Chip
        Positioned(
          right: 2.w,
          top: isTablet ? 1.h : 10.h,
          child: Container(
            height: isTablet ? 16.h : 24.h,
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Status == true ? Color(0xFFF4FFF1) : Color(0xFFFFF1F1),
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(
                color: Status == true ? Color(0xFFD7F2CD) : Color(0xFFF2CDCD),
              ),
            ),
            child: Center(
              child: Text(
                '${Status == true ? 'Active' : 'Inactive'}',
                style: TextStyle(
                  fontSize: isTablet ? 6.sp : 10.sp,
                  color: Status == true
                      ? Apptheme.appbarbackgroundcolor
                      : Color(0xFFEB3B3B),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
