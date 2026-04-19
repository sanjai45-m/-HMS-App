import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget buildTabBar(bool isTablet, TabController? tabController) {
  return Container(
    width: double.infinity,
    color: const Color(0xFFF4F5F4),
    padding: EdgeInsets.only(left: 16.w, top: 14.h, bottom: 10.h),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 255.w,
        height: 35.h,
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TabBar(
          controller: tabController,
          isScrollable: false,
          labelPadding: EdgeInsets.zero,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: EdgeInsets.zero,
          indicatorColor: Colors.transparent,
          dividerColor: Colors.transparent,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFF000000),
          labelStyle: TextStyle(
            fontSize: isTablet ? 13.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: isTablet ? 13.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
          indicator: BoxDecoration(
            color: const Color(0xFF75985E),
            borderRadius: BorderRadius.circular(5.r),
          ),
          tabs: const [
            Tab(
              child: Center(
                child: Text(
                  "Basic Information",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Tab(
              child: Center(
                child: Text(
                  "Operational Timings",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
