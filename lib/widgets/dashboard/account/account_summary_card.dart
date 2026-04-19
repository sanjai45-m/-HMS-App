import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../core/utils/helpers.dart';

class AccountSummaryCard extends StatelessWidget {
  const AccountSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(builder: (context, sizingInfo) {
      final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
     return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFDF8F4),
            Color(0xFFFFF7EB),
          ],
        ),
      ),
      child: _buildFullWidthCard(
        title: 'Total Revenue Today',
        value: '₹642,000',
        subtitle: '₹42,000 dues',
        imagePath: 'assets/images/revenue.png',
      ),
    );
  }
    );}

  /// ✅ Full-width single summary card with image
  Widget _buildFullWidthCard({
    required String title,
    required String value,
    required String subtitle,
    required String imagePath,
  }) {
    return ResponsiveBuilder(builder: (context, sizingInfo) {
      final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
      return Container(
      height: isTablet ? 95.h: 100.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAE8D6),
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE05C1A), width: 3),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// ---------- Left Side Texts ----------
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTextStyles.baseTextStyle().copyWith(
                    fontSize:isTablet ? 10.sp: 13.sp,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: AppTextStyles.baseTextStyle().copyWith(
                    fontSize: isTablet ? 12.sp:20.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: AppTextStyles.baseTextStyle().copyWith(
                    fontSize: isTablet ? 8.sp:12.sp,
                    color: const Color(0xFF827D7A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 10.w),

          /// ---------- Right Side Image ----------
          SizedBox(
            height: isTablet ? 40.h:60.h,
            width: isTablet ? 40.h:60.h,
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  } );
}
}
