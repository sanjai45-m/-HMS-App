import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget titleRow(String title, VoidCallback onAdd, bool isTablet) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: isTablet ? 15.sp : 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF303030),
        ),
      ),
      GestureDetector(
        onTap: onAdd,
        child: Image.asset(
          "assets/images/add.png",
          width: isTablet ? 22.w : 18.w,
          height: isTablet ? 22.w : 18.w,
        ),
      ),
    ],
  );
}
