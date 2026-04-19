import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../core/utils/helpers.dart';

class TourSummaryCard extends StatelessWidget {
  const TourSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return  ResponsiveBuilder(builder: (context, sizingInfo) {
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
      child: Column(
        children: [
          /// ---------- Row 1 (Full Width) ----------
          _buildFullWidthCard(
            title: 'Total Bookings',
            value: '15',
            subtitle: 'Todays tours',
          ),
          SizedBox(height: 10.h),

          /// ---------- Row 2 (Full Width) ----------
          _buildFullWidthCard(
            title: 'Confirmed',
            value: '12',
            subtitle: "Active tours",
          ),
          SizedBox(height: 10.h),

          /// ---------- Row 3 (Two Half Cards) ----------
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Pending',
                  value: '2',
                  subtitle: 'Awaiting confirmation',
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Cancelled',
                  value: '1',
                  subtitle: 'Cancelled',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
    );
        }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String subtitle,
  }) {
    return  ResponsiveBuilder(builder: (context, sizingInfo) {
      final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
     return Container(
      height:isTablet ? 85.h: 90.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 10.sp:13.sp,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize:isTablet ? 12.sp: 20.sp,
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
    );
  }
    ); }


  /// ✅ Used for Row 1 & 2 (full-width cards)
  Widget _buildFullWidthCard({
    required String title,
    required String value,
    required String subtitle,
  }) {
    return  ResponsiveBuilder(builder: (context, sizingInfo) {
      final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
     return Container(
      height: isTablet ? 85.h:90.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 10.sp:13.sp,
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
              fontSize:isTablet ? 8.sp: 12.sp,
              color: const Color(0xFF827D7A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
    );}
}
