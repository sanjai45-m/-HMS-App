import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildBottomButtons(
  bool isTablet,
  void Function()? _applyUpdate,
  BuildContext context,
) => Container(
  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
  decoration: BoxDecoration(
    color: Colors.white,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.08),
        blurRadius: 8,
        offset: const Offset(0, -2),
      ),
    ],
  ),
  child: SafeArea(
    child: Row(
      children: [
        Expanded(
          child: SizedBox(
            height: isTablet ? 28.h : 34.h,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                side: const BorderSide(color: Color(0xFFBDBDBD)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: SizedBox(
            height: isTablet ? 28.h : 34.h,
            child: ElevatedButton(
              onPressed: _applyUpdate,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                backgroundColor: const Color(0xFF75985E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
              child: Text(
                "Update",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 7.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);
