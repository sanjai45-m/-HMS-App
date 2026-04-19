import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RestaurantDashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final LinearGradient gradient;
  final LinearGradient? borderGradient;
  final Widget image;

  const RestaurantDashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.gradient,
    required this.image,
    this.subtitle,
    this.borderGradient,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      margin: EdgeInsets.symmetric(
          vertical: isTablet ? 12 : 8,
          horizontal: isTablet ? 16 : 12
      ),
      decoration: BoxDecoration(
        gradient: borderGradient,
        borderRadius: BorderRadius.circular(isTablet ? 12 : 8),
      ),
      child: Container(
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(isTablet ? 10.5 : 6.5),
        ),
        padding: EdgeInsets.all(isTablet ? 16 : 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: isTablet ? 8 : 6),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: EdgeInsets.only(top: isTablet ? 8 : 6),
                      child: Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 10.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.black54,
                        ),
                      ),
                    )
                ],
              ),
            ),
            SizedBox(
              height: isTablet ? 110 : 70,
              width: isTablet ? 110 : 70,
              child: image,
            )
          ],
        ),
      ),
    );
  }
}

class RestaurantCenterCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final LinearGradient borderGradient;
  final LinearGradient containerGradient;

  const RestaurantCenterCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.borderGradient,
    required this.containerGradient,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: borderGradient,
        borderRadius: BorderRadius.circular(8.r),
      ),

      child: Container(
        margin: const EdgeInsets.all(1.8),
        padding: EdgeInsets.all(isTablet ? 16 : 12),

        decoration: BoxDecoration(
          gradient: containerGradient,
          borderRadius: BorderRadius.circular(8.r),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 10.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 10.sp,
                fontWeight: FontWeight.w400,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RestaurantSmallCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Widget? image;
  final Color? borderColor;

  const RestaurantSmallCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.image,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor ?? Colors.transparent,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isTablet ? 18.5 : 14.5),
        ),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.all(isTablet ? 16 : 14).copyWith(
                right: (isTablet ? 85 : 60),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        fontWeight: FontWeight.w600,
                      )),
                  SizedBox(height: 5.h),
                  Text(value,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                      )),
                  SizedBox(height: isTablet ? 6.h : 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 8.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              right: isTablet ? 10 : 4,
              top: 0,
              bottom: 0,
              child: SizedBox(
                height: isTablet ? 75 : 45,
                width: isTablet ? 75 : 45,
                child: image ?? const SizedBox(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}