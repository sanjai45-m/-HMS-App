import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildUpdateButton(bool isTablet, void Function()? updateRestaurant) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, -2),
        ),
      ],
    ),
    child: SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
        child: GestureDetector(
          onTap: updateRestaurant,
          child: Container(
            height: isTablet ? 48.h : 42.h,
            decoration: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(6.r),
            ),
            alignment: Alignment.center,
            child: Text(
              "Update Restaurant",
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 15.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
