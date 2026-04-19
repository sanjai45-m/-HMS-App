import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

PreferredSizeWidget buildAppBar(bool isTablet, BuildContext context) {
  return PreferredSize(
    preferredSize: Size.fromHeight(isTablet ? 90.h : 80.h),
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF75985E), Color(0xFF567A3F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  'assets/images/white_back_button.png',
                  width: isTablet ? 20.w :33.w,
                  height:isTablet ? 20.h : 33.h,
                ),
              ),
              Text(
                "Update Restaurant",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 10.sp : 12.sp,
                ),
              ),
              SizedBox(width: 33.w),
            ],
          ),
        ),
      ),
    ),
  );
}
