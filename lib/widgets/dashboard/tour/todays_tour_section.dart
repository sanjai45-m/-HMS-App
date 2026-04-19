import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

class TodaysTourSection extends StatelessWidget {
  const TodaysTourSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> tours = [
      {
        'image': 'assets/images/tours.png', // <-- your image asset path
        'title': 'Rameswaram College',
        'name': 'Rajesh Kumar',
        'driver': 'Amit Singh',
        'price': '₹3,500',
        'guests': '4 guests',
      },
      {
        'image': 'assets/images/tours.png',
        'title': 'Rameswaram College',
        'name': 'Rajesh Kumar',
        'driver': 'Amit Singh',
        'price': '₹3,500',
        'guests': '4 guests',
      },
      {
        'image': 'assets/images/tours.png',
        'title': 'Rameswaram College',
        'name': 'Rajesh Kumar',
        'driver': 'Amit Singh',
        'price': '₹3,500',
        'guests': '4 guests',
      },
      {
        'image': 'assets/images/tours.png',
        'title': 'Rameswaram College',
        'name': 'Rajesh Kumar',
        'driver': 'Amit Singh',
        'price': '₹3,500',
        'guests': '4 guests',
      },
    ];

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Tour",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    "View All",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF00A86B),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 5.h),
            // List
            Container(
              color: const Color(0xFFF9F9F9),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tours.length,
                separatorBuilder: (_, __) => SizedBox(height: 8.h),
                itemBuilder: (context, index) {
                  final tour = tours[index];
                  return Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // --- Tour Image ---
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5.r),
                          child: Image.asset(
                            tour['image'],
                            width: isTablet ? 40.w : 60.w,
                            height: isTablet ? 40.w : 60.w,
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(width: 10.w),

                        // --- Tour Details ---
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title and Price Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      tour['title'],
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      text: tour['price'],
                                      style: TextStyle(
                                        fontSize: isTablet ? 10.sp : 13.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF00A86B),
                                      ),
                                      children: [
                                        TextSpan(
                                          text: ' Per Person',
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 10.sp,
                                            color: Colors.black54,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 2.h),

                              // Guest info
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    tour['name'],
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF827D7A),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        tour['guests'],
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: const Color(0xFF827D7A),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 3.h),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/icon9.png',
                                        width: isTablet ? 10.w : 14.w,
                                        height: isTablet ? 10.w : 14.w,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        tour['driver'],
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF827D7A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
