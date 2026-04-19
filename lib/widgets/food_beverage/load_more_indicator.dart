import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildLoadMoreIndicator() {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 16.h),
    child: const Center(
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
      ),
    ),
  );
}
