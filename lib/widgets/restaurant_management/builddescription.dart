import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildDescriptionBox(bool isTablet) {
  return Container(
    width: double.infinity,
    color: Colors.white,
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
    child: Text(
      "Update a new menu item and customize its price, type, and serving details.",
      style: TextStyle(
        fontSize: isTablet ? 14.sp : 12.sp,
        height: 1.4,
        color: const Color(0xFF303030),
      ),
    ),
  );
}
