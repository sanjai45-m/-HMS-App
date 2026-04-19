import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widgets/dashboard/restaurant/active_orders_card.dart';
import '../../widgets/dashboard/restaurant/kitchen_stations_Card.dart';
import '../../widgets/dashboard/restaurant/restaurant_summary_card.dart';
import '../../widgets/dashboard/restaurant/top_selling_card.dart';


class RestaurantTab extends StatelessWidget {
  final bool isTablet;

  const RestaurantTab({super.key, required this.isTablet});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Top Metric Cards (ADR, RevPAR, Avg Stay)
          Padding(
            padding: EdgeInsets.only(top: 5.h, ),
            child: RestaurantSummaryCard(),
          ),

          SizedBox(height: 12.h),

          // --- Room Occupancy Distribution (Pie Chart)
          ActiveOrdersSection(),

          SizedBox(height: 12.h),

          // --- Room Type Breakdown (Bar Chart)
         Padding(
             padding: EdgeInsets.only(left: 12.w, right: 12.w, ),
         child:  TopSellingItemsCard(isTablet: isTablet,),
          ),

          SizedBox(height: 12.h),

          // --- Room Type Occupancy Rates (Progress Bars)
       Padding(
        padding: EdgeInsets.only(left: 12.w, right: 12.w, ),
        child:KitchenStationsCard(isTablet: isTablet,),
       ),
        ],
      ),
    );
  }
}