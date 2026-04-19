import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildActionButton(String text, VoidCallback onTap, bool isTablet) {
  final isReset = text == "Reset";
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 25.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(color: const Color(0xFFDCDCDC)),
        ),
        child: isReset
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/reset.png',
                    width: isTablet ? 10.w : 16.w,
                    height: isTablet ? 10.h : 16.h,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF303030),
                    ),
                  ),
                ],
              )
            : Text(
                text,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF303030),
                ),
              ),
      ),
    ),
  );
}
