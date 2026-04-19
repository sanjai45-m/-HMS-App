import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../widgets/dashboard/property/occupancy_rates_card.dart';
import '../../widgets/dashboard/property/room_occupancy_card.dart';
import '../../widgets/dashboard/property/roomtype_card.dart';

class PropertyTab extends StatelessWidget {
  final bool isTablet;

  const PropertyTab({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            top: 16.h,
            bottom: 16.h,
            left: 12.w,
            right: 12.w,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Top Metric Cards (ADR, RevPAR, Avg Stay)
              Padding(
                padding: EdgeInsets.only(top: 5.h),
                child: _buildTopMetrics(),
              ),

              SizedBox(height: 12.h),

              // --- Room Occupancy Distribution (Pie Chart)
              OccupancyDistributionCard(),

              SizedBox(height: 12.h),

              // --- Room Type Breakdown (Bar Chart)
              RoomTypeBreakdownCard(),

              SizedBox(height: 12.h),

              // --- Room Type Occupancy Rates (Progress Bars)
              OccupancyRatesCard(selectedFilter: ''),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────
  //  ADR / RevPAR / Avg Stay Cards

  Widget _buildTopMetrics() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3D3),
            borderRadius: BorderRadius.circular(5.r),
            border: const Border(
              bottom: BorderSide(color: Color(0xFFC5B844), width: 3.0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ADR Today',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '₹4850.00',
                style: TextStyle(
                  fontSize: isTablet ? 10.sp : 14.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Average Daily Rate',
                style: TextStyle(
                  color: const Color(0xFFE05C1A),
                  fontSize: isTablet ? 8.sp : 10.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDE3),
                  borderRadius: BorderRadius.circular(5.r),
                  border: const Border(
                    bottom: BorderSide(color: Color(0xFFE05C1A), width: 3.0),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      right: -8.w,
                      bottom: 15.h,
                      child: Image.asset(
                        'assets/images/icon1.png',
                        height: isTablet ? 40.sp : 50.h,
                        width: isTablet ? 40.sp : 50.w,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RevPAR Today',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '₹3,540',
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Revenue Available Room',
                          style: TextStyle(
                            color: const Color(0xFFE05C1A),
                            fontSize: isTablet ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFCFF7FF),
                  borderRadius: BorderRadius.circular(5.r),
                  border: const Border(
                    bottom: BorderSide(color: Color(0xFF1AB2C9), width: 3.0),
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      right: -8.w,
                      bottom: 5.h,
                      child: Image.asset(
                        'assets/images/icon2.png',
                        height: isTablet ? 40.sp : 50.h,
                        width: isTablet ? 40.sp : 50.w,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Avg Length of Stay',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '2.8 days',
                          style: TextStyle(
                            fontSize: isTablet ? 10.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Average guest duration',
                          style: TextStyle(
                            color: const Color(0xFF1AB2C9),
                            fontSize: isTablet ? 8.sp : 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
