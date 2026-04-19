import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FilterChipWidget extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const FilterChipWidget({required this.label, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 6.w : 8.w, vertical: isTablet ? 4.h : 5.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: isTablet ? 7.sp : 10.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: isTablet ? 4.w : 6.w),
            Icon(Icons.keyboard_arrow_down, size: isTablet ? 12.sp : 15.sp),
          ],
        ),
      ),
    );
  }
}
