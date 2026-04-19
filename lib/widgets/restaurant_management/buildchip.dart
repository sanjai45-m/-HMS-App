import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildChip({required String text, required VoidCallback onRemove}) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
    decoration: BoxDecoration(
      color: const Color(0xFFE8F4F9),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: TextStyle(fontSize: 12.sp)),
        SizedBox(width: 6.w),
        GestureDetector(
          onTap: onRemove,
          child: Icon(Icons.close, size: 14.sp),
        ),
      ],
    ),
  );
}
