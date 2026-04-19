import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widgets/dashboard/tour/todays_tour_section.dart';
import '../../widgets/dashboard/tour/tour_summary_card.dart';

class TourTab extends StatelessWidget {
  final bool isTablet;

  const TourTab({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Top Metric Cards (ADR, RevPAR, Avg Stay)
          Padding(
            padding: EdgeInsets.only(top: 5.h),
            child: TourSummaryCard(),
          ),

          SizedBox(height: 12.h),

          // --- Room Occupancy Distribution
          TodaysTourSection(),

          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}