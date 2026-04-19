import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final Widget value;
  final String imagePath;
  const SummaryCard({
    required this.title,
    required this.value,
    required this.imagePath,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return SizedBox(
      width: 0.5.sw - 20.w,
      child: Container(
        padding: EdgeInsets.all(isTablet ? 8.r : 10.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Image.asset(imagePath, width: isTablet ? 12.w : 15.w, height: isTablet ? 13.h : 16.h),
                SizedBox(width: isTablet ? 3.w : 4.w),
                Text(
                  title,
                  style: TextStyle(color: Colors.grey, fontSize: isTablet ? 7.sp : 10.sp),
                ),
              ],
            ),
            SizedBox(height: isTablet ? 4.h : 6.h),
            value,
          ],
        ),
      ),
    );
  }
}
